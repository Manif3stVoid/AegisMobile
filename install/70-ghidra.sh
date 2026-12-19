#!/usr/bin/env bash
# Ghidra (headless + GUI) - full profile only. Large (~400MB + JDK).
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

GHIDRA_TAG="$(gh_latest_tag NationalSecurityAgency/ghidra)"
gh_release_dl NationalSecurityAgency/ghidra "ghidra_.*_PUBLIC_.*\\.zip" /tmp/ghidra.zip
unzip -q /tmp/ghidra.zip -d /opt
GHIDRA_DIR="$(find /opt -maxdepth 1 -type d -name 'ghidra_*' | head -n1)"
ln -sf "$GHIDRA_DIR/ghidraRun" "$BIN_DIR/ghidra"
ln -sf "$GHIDRA_DIR/support/analyzeHeadless" "$BIN_DIR/ghidra-headless"
rm -f /tmp/ghidra.zip

echo "[+] ghidra done (gui: 'ghidra', headless: 'ghidra-headless')"
