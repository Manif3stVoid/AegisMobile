#!/usr/bin/env bash
# Android static-analysis tooling: apktool, jadx, dex2jar, smali, SDK tools, etc.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

# --- apktool ---------------------------------------------------------------
APKTOOL_VER="$(gh_latest_tag iBotPeaches/Apktool | sed 's/^v//')"
curl -fsSL "https://raw.githubusercontent.com/iBotPeaches/Apktool/master/scripts/linux/apktool" \
    -o "$BIN_DIR/apktool"
curl -fsSL "https://github.com/iBotPeaches/Apktool/releases/download/v${APKTOOL_VER}/apktool_${APKTOOL_VER}.jar" \
    -o /usr/local/bin/apktool.jar
chmod +x "$BIN_DIR/apktool"

# --- jadx (CLI + GUI binaries, we use CLI) ---------------------------------
JADX_VER="$(gh_latest_tag skylot/jadx | sed 's/^v//')"
gh_release_dl skylot/jadx "jadx-${JADX_VER}\\.zip" /tmp/jadx.zip
mkdir -p "$TOOLS_DIR/jadx"
unzip -q /tmp/jadx.zip -d "$TOOLS_DIR/jadx"
ln -sf "$TOOLS_DIR/jadx/bin/jadx" "$BIN_DIR/jadx"
ln -sf "$TOOLS_DIR/jadx/bin/jadx-gui" "$BIN_DIR/jadx-gui"
rm -f /tmp/jadx.zip

# --- dex2jar ---------------------------------------------------------------
D2J_TAG="$(gh_latest_tag pxb1988/dex2jar)"
gh_release_dl pxb1988/dex2jar "dex-tools-.*\\.zip" /tmp/d2j.zip
unzip -q /tmp/d2j.zip -d "$TOOLS_DIR"
D2J_DIR="$(find "$TOOLS_DIR" -maxdepth 1 -type d -name 'dex-tools*' | head -n1)"
chmod +x "$D2J_DIR"/*.sh
for f in "$D2J_DIR"/d2j-*.sh; do
    ln -sf "$f" "$BIN_DIR/$(basename "$f" .sh)"
done
rm -f /tmp/d2j.zip

# --- smali / baksmali ------------------------------------------------------
SMALI_VER="$(curl -fsSL https://api.bitbucket.org/2.0/repositories/JesusFreke/smali/downloads 2>/dev/null | jq -r '.values[0].name' 2>/dev/null || echo '')"
# Fall back to a known-good mirror on GitHub maven if bitbucket is gone.
for t in smali baksmali; do
    curl -fsSL "https://bitbucket.org/JesusFreke/smali/downloads/${t}-2.5.2.jar" -o "/usr/local/bin/${t}.jar" 2>/dev/null \
        || curl -fsSL "https://github.com/baksmali/smali/releases/download/v2.5.2/${t}-2.5.2.jar" -o "/usr/local/bin/${t}.jar" 2>/dev/null \
        || echo "[!] ${t} download skipped"
    cat > "$BIN_DIR/${t}" <<EOF
#!/usr/bin/env bash
exec java -jar /usr/local/bin/${t}.jar "\$@"
EOF
    chmod +x "$BIN_DIR/${t}"
done

# --- apkeep (download APKs) ------------------------------------------------
gh_release_dl EFForg/apkeep "apkeep-x86_64-unknown-linux-gnu$" "$BIN_DIR/apkeep" \
    && chmod +x "$BIN_DIR/apkeep" || echo "[!] apkeep skipped"

echo "[+] android static done"
