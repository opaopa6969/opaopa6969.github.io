#!/bin/sh
# Volta Cluster. Only the last line invokes the installer (safe for a short pipe).
set -eu
unset GH_TOKEN GITHUB_TOKEN

fail() { printf 'Volta Cluster: %s\n' "$1" >&2; exit 1; }

digest() {
    if command -v sha256sum >/dev/null 2>&1; then
        result=$(sha256sum < "$1") || return 1
    else
        result=$(shasum -a 256 < "$1") || return 1
    fi
    printf '%s\n' "${result%% *}"
}

cleanup() {
    rm -f "$stage/download" "$stage/previous"
    rmdir "$stage"
}

download() {
    # No configuration files, credentials or redirects to plain HTTP.
    base=https://github.com/opaopa6969/opaopa6969.github.io/releases/download
    status=$(curl -q -s --proto '=https' --proto-redir '=https' -L --max-redirs 3 \
        --connect-timeout 20 --max-time 240 --max-filesize 67108864 \
        -w '%{http_code}' -o "$stage/download" "$base/volta-cluster-$tag/$asset" </dev/null) ||
        fail "Download failed. Check HTTPS access to GitHub or use --from DIR."
    [ "$status" = 200 ] || fail "HTTP $status for $asset ($tag)."
}

check_target() {
    [ -f "$target" ] && [ ! -L "$target" ] && [ -x "$target" ] || fail "Unsafe install target: $target"
    count=$(stat -c %h "$target" 2>/dev/null || stat -f %l "$target") || fail 'Cannot check link count'
    [ "$count" = 1 ] || fail 'Refusing a hard-linked executable.'
}

replace_previous() {
    [ "$upgrade" = yes ] || fail "Another version is installed. Stop Volta Cluster, then use --upgrade."
    case "$asset:$current" in
        volta-cluster-darwin-amd64:2275a29c0076ec51d963953d3a28b3632cd26d83a7dab38fff4a5bbe3f861bb6) old=v0.1.0 ;;
        volta-cluster-darwin-amd64:1fe2f96222ed0dbefcd39dbb7f50fe5ba2c9be8645779f56656649fdfcbde87b) old=v0.2.0 ;;
        volta-cluster-darwin-amd64:0a4a8c7935c3fc60c135f4aafcd61bc77273d8da55e3f379282a73f8cc6bc58a) old=v0.3.0 ;;
        volta-cluster-darwin-amd64:d4d77bcb678522280134ea3ef644ead4e096d17294e22cd94dd4891acd77164c) old=v0.4.0 ;;
        volta-cluster-darwin-amd64:cb1ddb18e2ed213b07e2c03eb49a72d501ae631fe2d0d508de6bd52f108c279f) old=v0.5.0 ;;
        volta-cluster-darwin-amd64:b0b26dd70123d7ec2acf58a5f875d1f246b926ab16b0450d6f7fbed1ae780fd6) old=v0.6.0 ;;
        volta-cluster-darwin-amd64:a4514bfb68a8e6473d2bf94b8bc52571e64db82971c5fa1ca0a2767655d6a28c) old=v0.7.0 ;;
        volta-cluster-darwin-amd64:1489680723857d00a926815c89994cb3be2f8ed1ce737a8f44018883d10ad2a1) old=v0.8.0 ;;
        volta-cluster-darwin-amd64:25adce37ecded48611e1c55409f8c63115154540a05dac731043e07c604e2b54) old=v0.9.0 ;;
        volta-cluster-darwin-amd64:d93811e7ada40a5cc1337ffe0f471baf3d402d6b07e632c3ef78d00ce3724bbd) old=v0.10.0 ;;
        volta-cluster-darwin-arm64:b6ab5945512038bda3e566272f7002691215564c3b12eef512b6cc9d80aeb0f1) old=v0.1.0 ;;
        volta-cluster-darwin-arm64:b1b062b6d27e4fd96f1d229caa1cfd84768e4072cb4f61318b4aa4197521315b) old=v0.2.0 ;;
        volta-cluster-darwin-arm64:f4bab7e509d8b3ed1a10b35d9532e0ea33b417d04242c6203f17b02ce5091701) old=v0.3.0 ;;
        volta-cluster-darwin-arm64:9cefdce7a12d1b6cb5f463b805560298cb6b924772c5ef1a86f274bbf307f051) old=v0.4.0 ;;
        volta-cluster-darwin-arm64:a5a0b31d31c00860d180360590ba4fca3a98dcaf4101e0d0907508e95a0a570a) old=v0.5.0 ;;
        volta-cluster-darwin-arm64:5bdab8b544c4117e4f26836e2c683fd3dc37c2990a3c4c985d91eec960b19aaf) old=v0.6.0 ;;
        volta-cluster-darwin-arm64:86ca1ffca270c381bf08863888d4724dab67e7e3245ff5bd60e2a1662953ecc0) old=v0.7.0 ;;
        volta-cluster-darwin-arm64:89432580e8b37f28a65acb47ab4638eb6ba317a5fa5134d3f9b4056e53ecc9d5) old=v0.8.0 ;;
        volta-cluster-darwin-arm64:d08f6f4cf6d1b788af2a1d37c9074a52a72eceb4201aa82edacdaaa086121e85) old=v0.9.0 ;;
        volta-cluster-darwin-arm64:f81d43451c39a76b687818c6dce9bd6d22d532bda2ecb7a20cc24b6b08b56070) old=v0.10.0 ;;
        volta-cluster-linux-amd64:c72736edd2a5ae3f31679e0b5faea1f2e3aaf12bebdfb7cbce68463be2ed1cd5) old=v0.1.0 ;;
        volta-cluster-linux-amd64:746f9c1cfcdcf5205e3f14ba4168e9ca397bc84d8b61d38e22fb8da4c81b67ec) old=v0.2.0 ;;
        volta-cluster-linux-amd64:39e94014c3a9595647435ed6d802f0a92d1a06ecaa1a1a3d0ec1be169ae8603d) old=v0.3.0 ;;
        volta-cluster-linux-amd64:8db8cbfa19a6220e81381bb046d6df4e3ed20553ddccc3a53c391ea7eed151ea) old=v0.4.0 ;;
        volta-cluster-linux-amd64:3aec6cb219fcfac9857cd7823641da506a5691d50fbb0b55010a532b1d4aad3c) old=v0.5.0 ;;
        volta-cluster-linux-amd64:e2c616fd9eec50bc51d0e387878e712d9fe74a9045ed42060c7007f238e6e77b) old=v0.6.0 ;;
        volta-cluster-linux-amd64:cfab66d0a530f67f37fc9664149047bbd62fc1b0a45a86445125f3776c817302) old=v0.7.0 ;;
        volta-cluster-linux-amd64:ad5b3e810808f8f7a6874783fce72b139c237af6385e6ef0980630f4dd8ac0c4) old=v0.8.0 ;;
        volta-cluster-linux-amd64:1dea60b685fda6f24dc9e7e49d0094b10814875f5bf0cc0ee4f870e55691156d) old=v0.9.0 ;;
        volta-cluster-linux-amd64:1202f2a299733a479f4f713d5a8c74c715d3e9863385dada622035a767f36409) old=v0.10.0 ;;
        volta-cluster-linux-arm64:10d2fc9c6d4a5523656d89877e4db2828ab1fb528b3838af537032121a1dbe08) old=v0.1.0 ;;
        volta-cluster-linux-arm64:1d283cc77400cc773f02f0ba3267b1f71f31ada3fa5893faed56eeb39578f287) old=v0.2.0 ;;
        volta-cluster-linux-arm64:5d57980c2429f48ad54434d1848879afde451a978d0d96bab6375f281a222227) old=v0.3.0 ;;
        volta-cluster-linux-arm64:d6a89044b5c6c9df3732c4416e2cabeb23c796361cecbc75a5b2191ed32b5ba6) old=v0.4.0 ;;
        volta-cluster-linux-arm64:49546c974ed3b0489eaf5a3752edb597477599218625baf4f6105e3d72a453b6) old=v0.5.0 ;;
        volta-cluster-linux-arm64:e6ba9cbf81f6a8e253275c6c70c1e75a6ae58525679cce3a6a35aaa70a4beba8) old=v0.6.0 ;;
        volta-cluster-linux-arm64:0b220e48a6c01088db0e2812677775eeb27f499472bdaf384b0366ea5543924c) old=v0.7.0 ;;
        volta-cluster-linux-arm64:da8b49c658126c72d136976eca2049d55e955cbcaf9d05198b60cba3be52f549) old=v0.8.0 ;;
        volta-cluster-linux-arm64:c9684303c13dc4ad617f3875227262097358b9cc13e122167efc3b559153714a) old=v0.9.0 ;;
        volta-cluster-linux-arm64:0273d99e2268c162789eeab3da606e3d8e34a8df97bdd591c5ccf5c899644344) old=v0.10.0 ;;
        *) fail 'Existing file is not a recognized previous release for this platform.' ;;
    esac
    backup=$target.$old
    [ ! -e "$backup" ] && [ ! -L "$backup" ] || fail "Backup already exists: $backup"
    # Publish an independent copy without replacing anything, then rename in place.
    cp "$target" "$stage/previous"
    chmod 700 "$stage/previous"
    [ "$(digest "$stage/previous")" = "$current" ] || fail 'Previous version changed.'
    ln "$stage/previous" "$backup" || fail 'Could not save previous version.'
    check_target
    [ "$(digest "$target")" = "$current" ] || fail 'Install target changed.'
    mv -f "$stage/download" "$target"
    printf 'Previous version: %s\n' "$backup"
}

install_volta() {
    tag=v0.11.0
    from='' upgrade=no setup=no
    dest="$HOME/.local/bin"
    while [ "$#" -gt 0 ]; do
        case "$1" in
            --from|--bin-dir)
                [ "$#" -ge 2 ] && [ -n "$2" ] || fail "Missing value for $1"
                case "$1" in --from) from=$2 ;; --bin-dir) dest=$2 ;; esac
                shift 2 ;;
            --upgrade) upgrade=yes; shift ;;
            --setup) setup=yes; shift ;;
            --help) printf '%s\n' "Volta Cluster $tag" \
                'sh install.sh [--from DIR] [--bin-dir DIR] [--upgrade] [--setup]'; return ;;
            *) fail 'Unknown option. Use --help.' ;;
        esac
    done
    case "$(uname -s)" in Linux) os=linux ;; Darwin) os=darwin ;; *) fail 'Use install.ps1 on Windows.' ;; esac
    case "$(uname -m)" in x86_64|amd64) arch=amd64 ;; arm64|aarch64) arch=arm64 ;; *) fail 'Unsupported CPU.' ;; esac
    asset=volta-cluster-$os-$arch
    case "$asset" in
        volta-cluster-darwin-amd64) pin=65cbfe69d97906e68e0d46e323db05e8611c917598170d165516730ae573ff5c ;;
        volta-cluster-darwin-arm64) pin=13dd99df84bc0ff7f66aa9504271012107ce02c0f5d8f6f734929e0af6d56653 ;;
        volta-cluster-linux-amd64) pin=7bd6d507b3ad464ebb0c43dbf4054b44cf834d45341d64e2a603a7fdace9778a ;;
        volta-cluster-linux-arm64) pin=91ec18ee88696aa18850ee03172d8c4d9028a0b0bd31de4b4a38a7dea0cacb7b ;;
        *) fail 'Unsupported platform.' ;;
    esac
    if [ "$setup" = yes ]; then
        ( : </dev/tty >/dev/tty ) 2>/dev/null || fail '--setup requires a terminal.'
    fi
    case "$from" in ''|/*) ;; *) from=$PWD/$from ;; esac
    case "$dest" in /*) ;; *) dest=$PWD/$dest ;; esac
    while [ "$dest" != / ] && [ "${dest%/}" != "$dest" ]; do dest=${dest%/}; done
    [ ! -L "$dest" ] || fail 'Refusing a linked install directory.'
    target=$dest/volta-cluster
    umask 077
    mkdir -p "$dest"
    stage=$(mktemp -d "$dest/.volta-cluster.XXXXXXXX")
    trap cleanup EXIT
    trap 'exit 1' HUP INT TERM
    printf 'Volta Cluster %s (%s/%s)\n' "$tag" "$os" "$arch"
    if [ -n "$from" ]; then
        [ -f "$from/$asset" ] && [ ! -L "$from/$asset" ] || fail "Missing or unsafe file: $asset"
        cp "$from/$asset" "$stage/download"
    else
        download
    fi
    [ "$(digest "$stage/download")" = "$pin" ] || fail "SHA256 mismatch: $asset"
    chmod 700 "$stage/download"
    if [ -e "$target" ] || [ -L "$target" ]; then
        check_target
        current=$(digest "$target") || fail 'Cannot read the installed version.'
        if [ "$current" != "$pin" ]; then replace_previous; fi
    else
        ln "$stage/download" "$target" || fail 'Cannot install without overwriting.'
    fi
    cleanup
    trap - EXIT HUP INT TERM
    quoted=$(printf %s "$target" | sed "s/'/'\\\\''/g")
    printf "Installed at %s\nCheck version: '%s' version\n" "$target" "$quoted"
    if [ "$setup" = yes ]; then
        printf "Restart default environment after setup: '%s' serve\n" "$quoted"
        exec "$target" setup </dev/tty >/dev/tty 2>&1
    fi
    printf "Next: '%s' ui\n" "$quoted"
}

install_volta "$@"
