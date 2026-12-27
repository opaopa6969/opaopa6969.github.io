"""Exercise the public installer without network access or GitHub secrets."""
from hashlib import sha256
from pathlib import Path
import os
import pty
import re
import select
import signal
import subprocess
import termios
import time
import tempfile
import unittest

root = Path(__file__).resolve().parent.parent / "volta-cluster"
sh = (root / "install.sh").read_text()
ps = (root / "install.ps1").read_text()
binary = b"fixture for one release"
installer = b"""#!/bin/sh
set -eu
test -z "${GH_TOKEN:-}${GITHUB_TOKEN:-}"
test "$1" = --from && test "$3" = --bin-dir && test "$5" = --sha256
test "$7" = --upgrade
test "$(sha256sum "$2/volta-cluster-linux-amd64" | cut -d' ' -f1)" = "$6" || exit 3
test "$(cat "$2/SHA256SUMS")" = "$6  volta-cluster-linux-amd64"
mkdir -p "$4"
cp "$2/volta-cluster-linux-amd64" "$4/installed"
"""
mock = r"""#!/usr/bin/python3
from pathlib import Path
import os, sys
params=sys.argv[1:]
header=sys.stdin.read()
out=Path(params[params.index('-o')+1])
assert 'GH_TOKEN' not in os.environ and 'GITHUB_TOKEN' not in os.environ
assert params[0]=='-q' and '=https' in params
assert 'test-only-value' not in str(params) and 'signed-link' not in str(params)
case=os.environ['CASE']
if '--config' not in params:
    assert header=='Authorization: Bearer test-only-value\n' and '@-' in params
    assert params[-1].startswith('https://api.github.com/repos/opaopa6969/volta-cluster/releases/assets/')
    if case=='unexpected':
        print('302 https://release-assets.githubusercontent.com.example.org/not-allowed')
    elif case=='direct':
        out.write_bytes(Path(out.name).read_bytes())
        print('200 ')
    elif case=='lost':
        sys.exit(22)
    elif case.isdigit():
        print(case+' ')
    else:
        print('302 https://release-assets.githubusercontent.com/abc?sig=signed-link&test=1')
else:
    assert 'Bearer' not in header and header.startswith('url = "https://release-assets.githubusercontent.com/')
    out.write_bytes(b'altered' if case==out.name else Path(out.name).read_bytes())
    print('503' if case=='storage' else '200')
"""


def fixture(base):
    (base / "volta-cluster-linux-amd64").write_bytes(binary)
    (base / "install.sh").write_bytes(installer)
    for name, content in {
        "curl": mock,
        "gh": "#!/bin/sh\ntouch invoked-gh\nexit 88\n",
        "uname": "#!/bin/sh\ncase $1 in -s) echo Linux;; -m) echo \"$CPU\";; esac\n",
    }.items():
        (base / name).write_text(content)
        (base / name).chmod(0o700)
    test = re.sub(r'(fetch \d+ install.sh )[0-9a-f]{64}', r'\g<1>' + sha256(installer).hexdigest(), sh)
    test = re.sub(r'(linux-amd64\)\s+id=\d+; pin=)[0-9a-f]{64}', r'\g<1>' + sha256(binary).hexdigest(), test)
    return test


class TestInstaller(unittest.TestCase):
    def test_release(self):
        self.assertEqual(re.search(r'tag=(v[\d.]+)', sh)[1], re.search(r"tag = '(v[\d.]+)'", ps)[1])
        pins = re.findall(r'\b[a-f0-9]{64}\b', sh + ps)
        self.assertEqual(8, len(set(pins)))
        self.assertEqual(8, len(pins))
        self.assertNotIn("Invoke-Expression", ps)
        self.assertIn("$request.AllowAutoRedirect = $false", ps)
        self.assertNotIn("gh release", sh + ps)

    def test_tty_restored(self):
        # A pipe carries the script, so input must come from the controlling tty.
        # Only dummy values and a fake curl are used here.
        with tempfile.TemporaryDirectory() as d:
            script = Path(d)/"get.sh"
            script.write_text(fixture(Path(d)))
            for case in ("direct", "401", "cancel"):
                payload = b"\x03" if case=="cancel" else b"test-only-value\n"
                with self.subTest(case=case):
                    pid, master = pty.fork()
                    if pid == 0:
                        os.chdir(d)
                        stream = os.open(script, os.O_RDONLY)
                        os.dup2(stream, 0)
                        os.execve("/bin/sh", ["sh","-s","--","--upgrade"],
                                  dict(HOME=d, PATH=d + ":/bin:/usr/bin", CPU="x86_64", CASE=case))
                    output = b""
                    sent = False
                    finished = False
                    try:
                        deadline = time.monotonic() + 6
                        while time.monotonic() < deadline:
                            if select.select([master], [], [], .05)[0]:
                                try:
                                    output += os.read(master, 4096)
                                except OSError:
                                    pass
                            if not sent and b"hidden): " in output:
                                self.assertFalse(termios.tcgetattr(master)[3] & termios.ECHO)
                                os.write(master, payload)
                                sent = True
                            child, status = os.waitpid(pid, os.WNOHANG)
                            if child:
                                finished = True
                                self.assertEqual(os.waitstatus_to_exitcode(status) == 0, case == "direct")
                                break
                        self.assertTrue(finished and sent)
                        self.assertTrue(termios.tcgetattr(master)[3] & termios.ECHO)
                        self.assertNotIn(b"test-only-value", output)
                    finally:
                        if not finished:
                            os.kill(pid, signal.SIGKILL)
                            os.waitpid(pid, 0)
                        os.close(master)

    def test_install(self):
        with tempfile.TemporaryDirectory() as d:
            base = Path(d)
            test = fixture(base)
            dest = base / "test dir"
            dest.mkdir()
            installed = dest / "installed"
            for case in ['offline', 'direct', 'redirect', 'lost', 'storage', '401', '403', '404',
                         'unexpected', 'no-token', 'bad-token', 'cpu', 'install.sh', 'volta-cluster-linux-amd64']:
                with self.subTest(case=case):
                    installed.write_bytes(b'original')
                    args = ["sh", "-s", "--", "--bin-dir", str(dest), "--upgrade"]
                    env = dict(PATH=d + ":/bin:/usr/bin", HOME=d, CPU="x86_64", CASE=case)
                    if case == 'offline':
                        args += ['--from', d]
                    elif case == 'cpu':
                        env['CPU'] = 'unknown'
                    elif case == 'bad-token':
                        env['GITHUB_TOKEN'] = 'test-only-value\nline'
                    elif case != 'no-token':
                        env['GH_TOKEN' if case == 'direct' else 'GITHUB_TOKEN'] = 'test-only-value'
                    proc = subprocess.run(args, input=test, cwd=d, capture_output=True, env=env,
                                          text=True, timeout=8, start_new_session=True)
                    success = case in ('offline', 'direct', 'redirect')
                    self.assertNotIn('test-only-value', proc.stderr + proc.stdout)
                    self.assertNotIn('signed-link', proc.stderr + proc.stdout)
                    self.assertNotIn("AssertionError", proc.stderr)
                    self.assertEqual(proc.returncode == 0, success, proc.stderr)
                    self.assertEqual(installed.read_bytes(), binary if success else b'original')
                    self.assertFalse((base / "invoked-gh").exists())


if __name__ == '__main__':
    unittest.main()
