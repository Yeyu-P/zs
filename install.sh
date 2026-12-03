#!/usr/bin/env bash
set -euo pipefail

prefix="${PREFIX:-$HOME/.local}"
install_zshrc=0
uninstall=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [--with-zshrc] [--uninstall]

Installs zs to ~/.local/bin/zs by default.

Options:
  --with-zshrc   Add the optional Ghostty auto-Zellij block to ~/.zshrc
  --uninstall    Remove zs and the managed ~/.zshrc block
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --with-zshrc) install_zshrc=1 ;;
        --uninstall) uninstall=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

if [[ "$install_zshrc" == 1 && "$uninstall" == 1 ]]; then
    echo "cannot combine --with-zshrc and --uninstall" >&2
    usage >&2
    exit 2
fi

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
bin_dir="$prefix/bin"
target="$bin_dir/zs"
zshrc="$HOME/.zshrc"
begin="# >>> zs ghostty auto-zellij >>>"
end="# <<< zs ghostty auto-zellij <<<"

remove_zshrc_block() {
    [[ -f "$zshrc" ]] || return 0
    local tmp rc=0
    tmp=$(mktemp)
    trap 'rm -f "$tmp"' RETURN
    awk -v begin="$begin" -v end="$end" '
        $0 == begin {
            if (skip) { err = 3; exit 3 }
            if (n > 0 && lines[n] == "") n--
            skip = 1
            next
        }
        $0 == end {
            if (!skip) { err = 4; exit 4 }
            skip = 0
            next
        }
        !skip { lines[++n] = $0 }
        END {
            if (err) exit err
            if (skip) exit 3
            for (i = 1; i <= n; i++) print lines[i]
        }
    ' "$zshrc" > "$tmp" || rc=$?
    if [[ "$rc" -ne 0 ]]; then
        echo "error: malformed zs block in $zshrc (missing or unmatched marker); refusing to modify $zshrc" >&2
        return 1
    fi
    cat "$tmp" > "$zshrc"
}

if [[ "$uninstall" == 1 ]]; then
    remove_zshrc_block
    rm -f -- "$target"
    echo "uninstalled zs"
    exit 0
fi

for dep in zellij fzf python3 timeout setsid realpath; do
    if ! command -v "$dep" >/dev/null 2>&1; then
        echo "missing dependency: $dep" >&2
        exit 1
    fi
done

if ! command -v ghostty >/dev/null 2>&1; then
    echo "warning: ghostty not found; zs will run in terminal (--tty) mode" >&2
fi

mkdir -p "$bin_dir"
install -m 0755 "$repo_dir/bin/zs" "$target"

if [[ "$install_zshrc" == 1 ]]; then
    touch "$zshrc"
    remove_zshrc_block
    {
        if [[ -s "$zshrc" ]]; then
            printf '\n'
        fi
        printf '%s\n' "$begin"
        cat "$repo_dir/shell/zshrc.zsh"
        if [[ "$(tail -c 1 "$repo_dir/shell/zshrc.zsh" 2>/dev/null | wc -l)" -eq 0 ]]; then
            printf '\n'
        fi
        printf '%s\n' "$end"
    } >> "$zshrc"
fi

echo "installed $target"
if [[ "$install_zshrc" == 1 ]]; then
    echo "updated $zshrc"
fi
