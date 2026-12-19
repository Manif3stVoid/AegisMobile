#!/usr/bin/env bash
# MobSF - Mobile Security Framework (static+dynamic web UI). Opt-in / full.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

git clone --depth 1 https://github.com/MobSF/Mobile-Security-Framework-MobSF.git "$TOOLS_DIR/mobsf"
cd "$TOOLS_DIR/mobsf"
# MobSF ships a setup script; run it but tolerate optional failures.
./setup.sh 2>/dev/null || PIP_INSTALL -r requirements.txt || echo "[!] MobSF deps partial"

cat > "$BIN_DIR/mobsf" <<EOF
#!/usr/bin/env bash
cd $TOOLS_DIR/mobsf && exec ./run.sh "\${1:-0.0.0.0:8000}"
EOF
chmod +x "$BIN_DIR/mobsf"

echo "[+] MobSF done (run: 'mobsf 0.0.0.0:8000', browse http://localhost:8000)"
