#!/usr/bin/env bash
# Dynamic instrumentation / reversing: radare2, r2frida, drozer, house,
# medusa, RMS, dexcalibur, and bundled frida-server binaries for devices.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

# --- radare2 ---------------------------------------------------------------
git clone --depth 1 https://github.com/radareorg/radare2.git "$TOOLS_DIR/radare2"
"$TOOLS_DIR/radare2/sys/install.sh" >/dev/null 2>&1 || "$TOOLS_DIR/radare2/sys/install.sh"

# --- r2frida ---------------------------------------------------------------
"$TOOLS_DIR/radare2/bin/r2pm" -Uci r2frida 2>/dev/null || echo "[!] r2frida skipped"

# --- drozer (Android attack framework) -------------------------------------
PIP_INSTALL drozer || pipx install drozer || echo "[!] drozer skipped"

# --- house (runtime mobile analysis via frida) -----------------------------
PIP_INSTALL house || echo "[!] house skipped"

# --- medusa (frida script framework) ---------------------------------------
git clone --depth 1 https://github.com/Ch0pin/medusa.git "$TOOLS_DIR/medusa" 2>/dev/null \
    && PIP_INSTALL -r "$TOOLS_DIR/medusa/requirements.txt" 2>/dev/null \
    && ln -sf "$TOOLS_DIR/medusa/medusa.py" "$BIN_DIR/medusa" || echo "[!] medusa skipped"

# --- RMS - Runtime Mobile Security -----------------------------------------
PIP_INSTALL rms-runtime-mobile-security || echo "[!] RMS skipped"

# --- dexcalibur (node) -----------------------------------------------------
npm install -g dexcalibur 2>/dev/null || echo "[!] dexcalibur skipped"

# --- frida-server binaries for common device ABIs --------------------------
FRIDA_VER="$(gh_latest_tag frida/frida | sed 's/^v//')"
mkdir -p /opt/frida-server
for abi in android-arm64 android-arm android-x86_64 ios-arm64; do
    url="https://github.com/frida/frida/releases/download/${FRIDA_VER}/frida-server-${FRIDA_VER}-${abi}.xz"
    out="/opt/frida-server/frida-server-${FRIDA_VER}-${abi}"
    if curl -fsSL "$url" -o "${out}.xz" 2>/dev/null; then
        xz -d "${out}.xz"
        chmod +x "$out"
        ln -sf "$out" "/opt/frida-server/frida-server-${abi}"
    else
        echo "[!] frida-server ${abi} skipped"
    fi
done

echo "[+] dynamic/instrumentation done (frida-server ${FRIDA_VER} in /opt/frida-server)"
