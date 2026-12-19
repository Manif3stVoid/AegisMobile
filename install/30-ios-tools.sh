#!/usr/bin/env bash
# iOS tooling that runs on Linux: libimobiledevice, class-dump, ipatool,
# frida-ios-dump, bagbak, plus host copies of device-side helpers
# (fsmon, dumpdecrypted, keychain-dumper) staged under /opt/ios-device.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

export DEBIAN_FRONTEND=noninteractive

# --- libimobiledevice suite + plist tools ----------------------------------
apt-get update
apt-get install -y --no-install-recommends \
    libimobiledevice6 libimobiledevice-utils \
    usbmuxd ideviceinstaller \
    libplist-utils \
    || echo "[!] some libimobiledevice packages unavailable on this arch"
apt-get clean && rm -rf /var/lib/apt/lists/*

# --- class-dump ------------------------------------------------------------
curl -fsSL "https://github.com/nygard/class-dump/releases/download/1.0/class-dump" \
    -o "$BIN_DIR/class-dump" 2>/dev/null && chmod +x "$BIN_DIR/class-dump" \
    || echo "[!] class-dump binary not fetched (macOS/device tool)"

# --- ipatool (App Store IPA downloader) ------------------------------------
gh_release_dl majd/ipatool "ipatool-.*-linux-amd64\\.tar\\.gz" /tmp/ipatool.tgz \
    && tar -xzf /tmp/ipatool.tgz -C /tmp \
    && mv /tmp/ipatool-*-linux-amd64/ipatool "$BIN_DIR/ipatool" 2>/dev/null \
    && chmod +x "$BIN_DIR/ipatool" \
    && rm -rf /tmp/ipatool* || echo "[!] ipatool skipped"

# --- frida-ios-dump (pull decrypted IPA from a jailbroken device) ----------
git clone --depth 1 https://github.com/AloneMonkey/frida-ios-dump.git "$TOOLS_DIR/frida-ios-dump"
PIP_INSTALL -r "$TOOLS_DIR/frida-ios-dump/requirements.txt" || true
cat > "$BIN_DIR/frida-ios-dump" <<EOF
#!/usr/bin/env bash
exec python3 $TOOLS_DIR/frida-ios-dump/dump.py "\$@"
EOF
chmod +x "$BIN_DIR/frida-ios-dump"

# --- bagbak (modern frida app dumper, runs via npm) ------------------------
npm install -g bagbak 2>/dev/null || echo "[!] bagbak skipped"

# --- device-side helpers: staged, push to device with adb/frida ------------
# These run ON the iOS device, not in the container. We stage known binaries.
mkdir -p /opt/ios-device
# dumpdecrypted source (compile on-device/with theos toolchain)
git clone --depth 1 https://github.com/stefanesser/dumpdecrypted.git /opt/ios-device/dumpdecrypted 2>/dev/null || true
# fsmon prebuilt binaries (filesystem monitor for iOS/Android)
gh_release_dl nowsecure/fsmon "fsmon-ios$" /opt/ios-device/fsmon-ios 2>/dev/null || echo "[!] fsmon-ios skipped"
gh_release_dl nowsecure/fsmon "fsmon-and-arm64$" /opt/ios-device/fsmon-and-arm64 2>/dev/null || echo "[!] fsmon-android skipped"
# keychain dumper (prebuilt)
gh_release_dl ptoomey3/Keychain-Dumper "keychain_dumper$" /opt/ios-device/keychain_dumper 2>/dev/null || echo "[!] keychain_dumper skipped"
chmod +x /opt/ios-device/* 2>/dev/null || true

echo "[+] ios tools done (device-side helpers staged in /opt/ios-device)"
