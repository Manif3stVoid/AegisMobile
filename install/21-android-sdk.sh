#!/usr/bin/env bash
# Android platform-tools (adb, fastboot) + optional cmdline-tools/build-tools.
# adb installs in every profile; the heavy SDK only when INSTALL_SDK=1.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

# --- platform-tools: adb / fastboot (always) -------------------------------
curl -fsSL "https://dl.google.com/android/repository/platform-tools-latest-linux.zip" \
    -o /tmp/platform-tools.zip
unzip -q /tmp/platform-tools.zip -d /opt/android
ln -sf /opt/android/platform-tools/adb "$BIN_DIR/adb"
ln -sf /opt/android/platform-tools/fastboot "$BIN_DIR/fastboot"
rm -f /tmp/platform-tools.zip

# --- full Android SDK cmdline-tools (opt-in, large) ------------------------
if [ "${INSTALL_SDK:-0}" = "1" ]; then
    export ANDROID_HOME=/opt/android/sdk
    mkdir -p "$ANDROID_HOME/cmdline-tools"
    curl -fsSL "https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip" \
        -o /tmp/cmdline.zip
    unzip -q /tmp/cmdline.zip -d "$ANDROID_HOME/cmdline-tools"
    mv "$ANDROID_HOME/cmdline-tools/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
    rm -f /tmp/cmdline.zip
    yes | "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" --licenses >/dev/null 2>&1 || true
    "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" "build-tools;34.0.0" >/dev/null 2>&1 || true
    ln -sf "$ANDROID_HOME/build-tools/34.0.0/apksigner" "$BIN_DIR/apksigner" 2>/dev/null || true
    ln -sf "$ANDROID_HOME/build-tools/34.0.0/zipalign" "$BIN_DIR/zipalign" 2>/dev/null || true
    ln -sf "$ANDROID_HOME/build-tools/34.0.0/aapt2" "$BIN_DIR/aapt2" 2>/dev/null || true
    echo "[+] full Android SDK installed"
else
    echo "[i] skipping full Android SDK (set INSTALL_SDK=1 to include)"
fi

echo "[+] android sdk/platform-tools done"
