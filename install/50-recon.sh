#!/usr/bin/env bash
# Recon / secret-scanning extras: nuclei, trufflehog. (semgrep/mvt via python.)
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

# --- nuclei ----------------------------------------------------------------
NUCLEI_VER="$(gh_latest_tag projectdiscovery/nuclei | sed 's/^v//')"
gh_release_dl projectdiscovery/nuclei "nuclei_${NUCLEI_VER}_linux_amd64\\.zip" /tmp/nuclei.zip \
    && unzip -q -o /tmp/nuclei.zip -d /tmp/nuclei \
    && mv /tmp/nuclei/nuclei "$BIN_DIR/nuclei" \
    && chmod +x "$BIN_DIR/nuclei" \
    && rm -rf /tmp/nuclei* || echo "[!] nuclei skipped"

# --- trufflehog ------------------------------------------------------------
curl -fsSL https://raw.githubusercontent.com/trufflesecurity/trufflehog/main/scripts/install.sh \
    | sh -s -- -b "$BIN_DIR" 2>/dev/null || echo "[!] trufflehog skipped"

echo "[+] recon done"
