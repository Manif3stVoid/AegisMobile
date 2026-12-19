#!/usr/bin/env bash
# Python-based tooling: Frida, objection, androguard, scanners, MITM, etc.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

python3 -m pip install --no-cache-dir --break-system-packages pipx 2>/dev/null \
    || python3 -m pip install --no-cache-dir pipx
python3 -m pipx ensurepath || true

PIP_INSTALL \
    frida-tools \
    objection \
    androguard \
    apkleaks \
    apkid \
    quark-engine \
    mitmproxy \
    semgrep \
    mvt \
    r2pipe \
    frida

# qark (Quick Android Review Kit) — tolerate failure, it has heavy deps.
PIP_INSTALL qark || echo "[!] qark install skipped"

echo "[+] python tools done"
