#!/bin/sh
# Volta Cluster. The last line is the only invocation, so a short read cannot install.
set +x
set -eu

fail() { printf 'Volta Cluster: %s\n' "$1" >&2; exit 1; }

restore_tty() {
    if [ -n "$saved_tty" ]; then
        stty "$saved_tty" </dev/tty
        saved_tty=''
        printf '\n' >/dev/tty
    fi
}

cleanup() {
    restore_tty
    rm -f "$stage/install.sh" "$stage/$asset" "$stage/SHA256SUMS"
    rmdir "$stage"
}

verify() {
    if command -v sha256sum >/dev/null 2>&1; then
        digest=$(sha256sum < "$1") || fail 'sha256sum failed'
    else
        digest=$(shasum -a 256 < "$1") || fail 'shasum failed'
    fi
    [ "${digest%% *}" = "$2" ] || fail "SHA256 mismatch for ${1##*/}"
}

fetch() {
    if [ -n "$source_dir" ]; then
        [ -f "$source_dir/$2" ] || fail "Missing $2"
        cp "$source_dir/$2" "$stage/$2"
    else
        # Pass the header over a pipe. Never send it to the storage host.
        api=https://api.github.com/repos/opaopa6969/volta-cluster/releases/assets
        response=$(printf 'Authorization: Bearer %s\n' "$access" |
            curl -q --silent --proto '=https' --connect-timeout 20 --max-time 240 \
                -H @- -H 'Accept: application/octet-stream' -o "$stage/$2" \
                -w '%{http_code} %{redirect_url}' "$api/$1") ||
            fail "GitHub API connection failed. Check HTTPS access for $tag."
        case "$response" in
            '200 '*) ;;
            '302 https://release-assets.githubusercontent.com/'*|\
            '302 https://objects.githubusercontent.com/'*|\
            '302 https://github-releases.githubusercontent.com/'*)
                url=${response#302 }
                case "$url" in *[!a-zA-Z0-9_.~:/?@%\&=,+-]*) fail 'Invalid download URL' ;; esac
                status=$(printf 'url = "%s"\n' "$url" |
                    curl -q --config - --silent --proto '=https' --connect-timeout 20 \
                        --max-time 240 -o "$stage/$2" -w '%{http_code}') ||
                    fail "Download failed for $2"
                [ "$status" = 200 ] || fail "Storage returned HTTP $status for $2" ;;
            '401 '*) fail 'GitHub refused the token. Check its validity and expiry.' ;;
            '403 '*) fail 'GitHub denied access. Check Contents: read, SSO and the API rate limit.' ;;
            '404 '*) fail "Check read access to opaopa6969/volta-cluster and the $tag release ($2)." ;;
            *) fail "Unexpected GitHub response for $tag ($2)." ;;
        esac
    fi
    verify "$stage/$2" "$3"
}

install_volta() {
    tag=v0.3.0
    saved_tty='' source_dir='' upgrade='' setup=''
    dest="$HOME/.local/bin"
    unset access
    unset response url
    access=${GH_TOKEN:-${GITHUB_TOKEN:-}}
    unset GH_TOKEN GITHUB_TOKEN
    while [ "$#" -gt 0 ]; do
        case "$1" in
            --from|--bin-dir)
                [ "$#" -ge 2 ] && [ -n "$2" ] || fail "Missing value for $1"
                case "$1" in --from) source_dir=$2 ;; --bin-dir) dest=$2 ;; esac
                shift 2 ;;
            --upgrade) upgrade=--upgrade; shift ;;
            --setup) setup=--setup; shift ;;
            --help) printf '%s\n' "Volta Cluster $tag" \
                'sh install.sh [--from DIR] [--bin-dir DIR] [--upgrade] [--setup]' \
                'Read-only GitHub token via terminal, GH_TOKEN or GITHUB_TOKEN.'; return ;;
            *) fail 'Unknown option. Use --help.' ;;
        esac
    done
    case "$(uname -s)" in Linux) os=linux ;; Darwin) os=darwin ;; *) fail 'Use install.ps1 on Windows' ;; esac
    case "$(uname -m)" in x86_64|amd64) arch=amd64 ;; arm64|aarch64) arch=arm64 ;; *) fail 'Unsupported CPU' ;; esac
    asset=volta-cluster-$os-$arch
    case "$os-$arch" in
        linux-amd64)  id=950397188; pin=39e94014c3a9595647435ed6d802f0a92d1a06ecaa1a1a3d0ec1be169ae8603d ;;
        linux-arm64)  id=950397192; pin=5d57980c2429f48ad54434d1848879afde451a978d0d96bab6375f281a222227 ;;
        darwin-amd64) id=950397138; pin=0a4a8c7935c3fc60c135f4aafcd61bc77273d8da55e3f379282a73f8cc6bc58a ;;
        darwin-arm64) id=950397135; pin=f4bab7e509d8b3ed1a10b35d9532e0ea33b417d04242c6203f17b02ce5091701 ;;
    esac
    umask 077
    case "$source_dir" in
        '') command -v curl >/dev/null 2>&1 || fail 'Install curl or use --from DIR.' ;;
        /*) ;;
        *) source_dir=$PWD/$source_dir ;;
    esac
    stage=$(mktemp -d /tmp/volta-install.XXXXXXXX)
    trap cleanup EXIT
    trap 'exit 1' HUP INT TERM
    if [ -z "$source_dir" ]; then
        if [ -z "$access" ]; then
            saved_tty=$(stty -g 2>/dev/null </dev/tty) ||
                fail 'Private download. Provide GH_TOKEN, GITHUB_TOKEN or --from DIR.'
            printf 'GitHub token (opaopa6969/volta-cluster, Contents: read, hidden): ' >/dev/tty
            stty -echo </dev/tty
            IFS= read -r access </dev/tty || fail 'Cannot read token.'
            restore_tty
        fi
        case "$access" in ''|*[!A-Za-z0-9_-]*) fail 'Invalid token format' ;; esac
    fi
    printf 'Volta Cluster %s (%s/%s)\n' "$tag" "$os" "$arch"
    fetch 950397143 install.sh f1d9d3b488a49af738073edf3c9eeff65a3fb64f7b7a396b4b37459129f23fe6
    fetch "$id" "$asset" "$pin"
    unset access response url
    printf '%s  %s\n' "$pin" "$asset" > "$stage/SHA256SUMS"
    # Only the two fixed option names above may expand to zero arguments.
    sh "$stage/install.sh" --from "$stage" --bin-dir "$dest" --sha256 "$pin" $upgrade $setup
}

install_volta "$@"
