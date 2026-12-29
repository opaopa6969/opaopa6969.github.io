"""Public one-liner tests, using only local fixtures."""
from hashlib import sha256
from pathlib import Path
import json
import os
import re
import subprocess
import tempfile
import unittest

root = Path(__file__).resolve().parent.parent / "volta-cluster"
sh = (root / "install.sh").read_text()
ps = (root / "install.ps1").read_text()
guide = (root / "index.md").read_text()
apps = (root / "apps.md").read_text()
history = sorted(set(re.findall(r"old=(v[\d.]+)", sh)))
version = re.search(r"tag=(v[\d.]+)", sh)[1]
download = "https://github.com/opaopa6969/opaopa6969.github.io/releases/download"
fixture = b"fixture binary\n"
previous = b"previous binary\n"

mock = r"""#!/usr/bin/python3
import os, sys
from pathlib import Path
params = sys.argv[1:]
assert not os.getenv("GH_TOKEN") and not os.getenv("GITHUB_TOKEN")
assert "test-only" not in str(params)
assert params[0] == "-q" and "-L" in params and params.count("=https") == 2
assert "-H" not in params and "--header" not in params and "--user" not in params
assert sys.stdin.read() == ""
assert params[-1] == os.environ["EXPECTED"]
Path("requested").touch()
case = os.environ["CASE"]
if case == "lost":
    sys.exit(22)
out = Path(params[params.index("-o") + 1])
out.write_bytes(b"altered" if case in ("bad", "bad-upgrade") else b"fixture binary\n")
print(case if case.isdecimal() else "200")
"""


def executable(path, text):
    path.write_text(text)
    path.chmod(0o700)


class TestPublicPages(unittest.TestCase):
    def test_start_commands(self):
        # JavaScript が無効な場合の表示とコピー元は同じコードブロックを使う。
        url = "https://opaopa6969.github.io/volta-cluster/"
        self.assertIn(f"\nrelease: {version}\n", guide)
        blocks = re.findall(r"^```(?:sh|powershell)\n(.*?)\n```", guide.split('id="guide"')[0], re.M | re.S)
        self.assertEqual(blocks, [
            f'curl -qfsSL {url}install.sh | sh\n"$HOME/.local/bin/volta-cluster" ui',
            f"& ([scriptblock]::Create((Invoke-RestMethod '{url}install.ps1')))\n"
            r'& "$env:LOCALAPPDATA\Programs\volta-cluster\volta-cluster.exe" ui',
        ])

    def test_landing_destinations(self):
        for document in (guide, apps):
            self.assertIn("\nlayout: volta\n", document)
        source = (root.parent / "_layouts/volta.html").read_text()
        for name in re.findall(r"{% include (volta-[\w-]+\.html) %}", source):
            source += (root.parent / "_includes" / name).read_text()
        source += guide
        ids = re.findall(r'\bid="([^"]+)"', source)
        self.assertEqual(len(ids), len(set(ids)))
        destinations = set(re.findall(r'href="(?:/volta-cluster/)?#([^"]+)"', source))
        self.assertTrue({"install", "guide", "gpu", "agents", "routing", "faq", "products"} <= destinations)
        self.assertFalse(destinations - set(ids))
        assets = set(re.findall(r'(?:src|href)="(?:/volta-cluster/)?assets/([\w.-]+)"', source))
        self.assertTrue({"volta.css", "volta.js", "network.webp"} <= assets)
        for name in assets:
            path = root / "assets" / name
            self.assertGreater(path.stat().st_size, 0)
            if path.suffix == ".webp":
                self.assertEqual(path.read_bytes()[8:12], b"WEBP")
        symbols = (root / "assets/icons.svg").read_text()
        for name in set(re.findall(r'include volta-icon\.html name="([^"]+)"', source)):
            self.assertIn(f'<symbol id="{name}"', symbols)


class TestInstaller(unittest.TestCase):
    def test_release(self):
        self.assertEqual(version, re.search(r"tag = '(v[\d.]+)'", ps)[1])
        self.assertIn("volta-cluster-" + version, guide)
        for name in ("SHA256SUMS", "NOTICES.txt"):
            self.assertIn(f"{download}/volta-cluster-{version}/{name}", guide)
        self.assertIn("[追加製品の案内](apps/", guide)
        self.assertIn("install --edition current volta-platform", guide)
        self.assertIn("volta-cluster machine plan", apps)
        self.assertIn("volta-cluster machine install", apps)
        self.assertIn("volta-cluster machine pack", apps)
        self.assertIn(download, sh)
        self.assertIn(download, ps)
        for word in ("Read-Host", "Authorization", "gh release", "api.github.com", "Invoke-Expression"):
            self.assertNotIn(word, sh + ps)
        self.assertIn("$request.AllowAutoRedirect = $false", ps)
        self.assertIn("$request.UseDefaultCredentials = $false", ps)
        self.assertTrue(sh.endswith('\ninstall_volta "$@"\n'))
        values = re.findall(r"\b[a-f0-9]{64}\b", sh + ps)
        self.assertEqual(len(values), len(set(values)))
        self.assertEqual(len(values), 6 * (1 + len(history)))
        self.assertEqual(len(re.findall(r"pin=[a-f0-9]{64}", sh)), 4)
        self.assertEqual(len(re.findall(r"\$pin = '[a-f0-9]{64}'", ps)), 2)

    def test_signed_update(self):
        data = (root / "stable.json").read_bytes()
        self.assertLessEqual(len(data), 256 * 1024)
        manifest = json.loads(data)
        def encode(value):
            return json.dumps(value, separators=(",", ":")).encode()
        self.assertEqual(encode(manifest) + b"\n", data)
        self.assertEqual(manifest["schema"], "volta-cluster/stable/v1")
        signature = bytes.fromhex(manifest.pop("signature"))
        self.assertEqual(64, len(signature))
        # Independently verify the exact payload, using the public key
        # pinned in the application. OpenSSL is needed only on the CI host.
        public = bytes.fromhex("12afda0de4257bfd524ee3f3646bb3c0d206fba26cf53956024853d08bbc5327")
        with tempfile.TemporaryDirectory() as tmp:
            d = Path(tmp)
            (d / "key.der").write_bytes(bytes.fromhex("302a300506032b6570032100") + public)
            (d / "message").write_bytes(encode(manifest))
            (d / "signature").write_bytes(signature)
            subprocess.run(["openssl", "pkeyutl", "-verify", "-rawin", "-pubin",
                            "-keyform", "DER", "-inkey", "key.der", "-in", "message",
                            "-sigfile", "signature"], check=True, cwd=d, stdout=subprocess.DEVNULL)

        pins = dict(re.findall(r"(volta-cluster-[a-z0-9-]+)\) pin=([a-f0-9]{64})", sh))
        pins.update(re.findall(r"\$asset = '([^']+)'\s+\$pin = '([a-f0-9]{64})'", ps))
        self.assertEqual(len(pins), 6)
        releases = manifest["releases"]
        self.assertEqual(releases[-1]["version"], version)
        self.assertEqual(releases[0]["version"], "v0.6.0")
        past = {(name, old): digest for name, digest, old in re.findall(
            r"(volta-cluster-[a-z0-9-]+):([a-f0-9]{64})\) old=(v[\d.]+)", sh)}
        for file, body in re.findall(r"\$asset = '([^']+)'[^{]+\$versions = @\{([^}]+)\}", ps):
            for digest, old in re.findall(r"'([a-f0-9]{64})' = '(v[\d.]+)'", body):
                past[file, old] = digest
        self.assertEqual(len(past), len(history) * len(pins))
        def parts(tag):
            return tuple(map(int, tag[1:].split(".")))
        signed = sorted((tag for tag in history if parts(tag) >= parts("v0.6.0")), key=parts)
        self.assertEqual([entry["version"] for entry in releases], signed + [version])
        self.assertGreater(parts(version), parts(signed[-1]))
        for release in releases:
            self.assertEqual(set(release["binaries"]), set(pins))
            for file, item in release["binaries"].items():
                self.assertTrue(0 < item["size"] <= 128 * 1024 * 1024)
                if release["version"] == version:
                    # Both public installers cap downloads at 64 MiB.
                    self.assertLessEqual(item["size"], 64 * 1024 * 1024)
                    self.assertEqual(item["sha256"], pins[file])
                else:
                    self.assertIn(release["version"], history)
                    self.assertEqual(item["sha256"], past[file, release["version"]])
        for word in ["stable.json", "本体更新", "全選択", "サービスを開く", "apps/#service-start"]:
            self.assertIn(word, guide)

        for word in ('id="service-start"', "端末専用 Gateway", "負荷分散", version):
            self.assertIn(word, apps)

    def test_known_versions(self):
        # Every supported release needs a separate backup pin on each OS/CPU.
        self.assertTrue({"v0.1.0", "v0.2.0", "v0.3.0", "v0.4.0", "v0.5.0", "v0.6.0", "v0.7.0", "v0.8.0", "v0.9.0", "v0.10.0"}.issubset(history))
        self.assertNotIn(version, history)
        for old in history:
            self.assertIn(old, guide)
            self.assertEqual(4, sh.count(" old=" + old + " ;;"))
            self.assertEqual(2, ps.count(" = '" + old + "'"))
            for cpu, system, target in (
                ("x86_64", "Linux", "linux-amd64"), ("aarch64", "Linux", "linux-arm64"),
                ("x86_64", "Darwin", "darwin-amd64"), ("arm64", "Darwin", "darwin-arm64"),
            ):
                with self.subTest(version=old, asset=target):
                    self.probe("upgrade", cpu, system, target, old)

    def probe(self, case, cpu="x86_64", system="Linux", expected="linux-amd64", old="v0.1.0"):
        with tempfile.TemporaryDirectory() as d:
            home = Path(d)
            executable(home / "curl", mock)
            executable(home / "gh", "#!/bin/sh\ntouch invoked-gh\nexit 88\n")
            executable(home / "uname", '#!/bin/sh\ncase $1 in -s) echo "$OS";; -m) echo "$CPU";; esac\n')
            dest = home / "bin with ' and space"
            dest.mkdir()
            target = dest / "volta-cluster"
            backup = dest / ("volta-cluster." + old)
            asset = "volta-cluster-" + expected
            args = ["/bin/sh", "-s", "--", "--bin-dir", str(dest)]
            if case == "offline" or case == "missing":
                args += ["--from", d]
                if case == "offline":
                    (home / asset).write_bytes(fixture)
            if case in ("upgrade", "refuse", "backup", "bad-upgrade"):
                target.write_bytes(previous)
                target.chmod(0o700)
            if case == "backup":
                backup.write_bytes(b"safe")
            if case == "unknown":
                target.write_bytes(b"mine")
                target.chmod(0o700)
            if case == "links" or case == "hard":
                anchor = home / "keep"
                anchor.write_bytes(previous)
                anchor.chmod(0o700)
                if case == "links":
                    target.symlink_to(anchor)
                else:
                    os.link(anchor, target)
            if case != "refuse":
                args.append("--upgrade")
            before = target.read_bytes() if target.exists() else None
            env = dict(HOME=d, PATH=d + ":/bin:/usr/bin", CPU=cpu, OS=system, CASE=case,
                       EXPECTED=f"{download}/volta-cluster-{version}/{asset}")
            if case == "ignored":
                env.update(GH_TOKEN="test-only", GITHUB_TOKEN="test-only")
            script = re.sub(r"pin=[a-f0-9]{64}", "pin=" + sha256(fixture).hexdigest(), sh)
            script = re.sub(r"[a-f0-9]{64}\) old=" + re.escape(old), sha256(previous).hexdigest()+") old="+old, script)
            ok = case in ("direct", "offline", "ignored", "upgrade")
            for _ in range(2 if ok else 1):
                proc = subprocess.run(args, input=script, cwd=d, env=env, text=True,
                                      capture_output=True, start_new_session=True, timeout=8)
                self.assertEqual(proc.returncode == 0, ok, proc.stderr)
                self.assertNotIn("test-only", proc.stderr + proc.stdout)
                self.assertNotIn("AssertionError", proc.stderr)
                self.assertEqual(target.read_bytes() if target.exists() else None, fixture if ok else before)
                self.assertFalse(list(dest.glob(".volta-cluster.*")))
                self.assertFalse((home / "invoked-gh").exists())
                self.assertEqual((home / "requested").exists(), case not in ("offline", "missing", "cpu"))
                if ok:
                    self.assertEqual(0o700, target.stat().st_mode & 0o777)
                if case == "upgrade":
                    self.assertEqual(previous, backup.read_bytes())
                if case == "backup":
                    self.assertEqual(b"safe", backup.read_bytes())
                if case in ("refuse", "bad-upgrade"):
                    self.assertFalse(backup.exists())

    def test_keep_v090_on_failed_upgrade(self):
        for case in ("refuse", "bad-upgrade", "backup"):
            with self.subTest(case=case):
                self.probe(case, old="v0.9.0")

    def test_keep_v0100_on_failed_upgrade(self):
        for case in ("refuse", "bad-upgrade", "backup"):
            with self.subTest(case=case):
                self.probe(case, old="v0.10.0")

    def test_pairing_guide(self):
        for step in ("ssh pair --help", "ssh pair cancel", "照合値", "逆方向", "--purpose master", "ssh remove"):
            self.assertIn(step, guide)

    def test_install(self):
        for case in ("direct", "offline", "missing", "lost", "302", "401", "403", "404", "503",
                     "ignored", "bad", "upgrade", "refuse", "unknown", "backup", "links", "hard"):
            with self.subTest(case=case):
                self.probe(case)

    def test_platforms(self):
        self.probe("direct", "arm64", "Darwin", "darwin-arm64")
        self.probe("direct", "x86_64", "Darwin", "darwin-amd64")
        self.probe("direct", "aarch64", "Linux", "linux-arm64")
        self.probe("cpu", "unknown")


if __name__ == "__main__":
    unittest.main()
