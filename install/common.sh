#!/usr/bin/env bash
# Shared helpers sourced by the per-group install scripts.
set -euo pipefail

# pip that works on both externally-managed (PEP 668) and classic images.
pipx_install() {
    # Install a CLI app in an isolated venv via pipx when available, else pip.
    if command -v pipx >/dev/null 2>&1; then
        pipx install "$@"
    else
        PIP_INSTALL "$@"
    fi
}

PIP_INSTALL() {
    python3 -m pip install --no-cache-dir --break-system-packages "$@" 2>/dev/null \
        || python3 -m pip install --no-cache-dir "$@"
}

# Download a GitHub release asset. Usage: gh_release_dl <repo> <asset-grep> <out>
gh_release_dl() {
    local repo="$1" pattern="$2" out="$3"
    local url
    url=$(curl -fsSL "https://api.github.com/repos/${repo}/releases/latest" \
        | jq -r ".assets[] | select(.name | test(\"${pattern}\")) | .browser_download_url" \
        | head -n1)
    if [ -z "$url" ] || [ "$url" = "null" ]; then
        echo "[!] no asset matching '${pattern}' in ${repo} latest release" >&2
        return 1
    fi
    echo "[*] downloading ${url}"
    curl -fsSL "$url" -o "$out"
}

# Latest release tag for a repo (e.g. v1.2.3)
gh_latest_tag() {
    curl -fsSL "https://api.github.com/repos/$1/releases/latest" | jq -r '.tag_name'
}

TOOLS_DIR=/opt/tools
BIN_DIR=/usr/local/bin
mkdir -p "$TOOLS_DIR" "$BIN_DIR"
