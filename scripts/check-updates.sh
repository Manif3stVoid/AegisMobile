#!/usr/bin/env bash
#
# check-updates.sh — compare installed/pinned tool versions against the
# latest upstream releases listed in tools.json.
#
# Usage:
#   check-updates.sh                 # report all tools, outdated highlighted
#   check-updates.sh --group ios     # only one group
#   check-updates.sh --json          # machine-readable output
#   check-updates.sh --update-manifest  # write latest versions into tools.json 'pinned'
#
# Sources supported: github (releases), pypi, npm. 'manual'/'apt' are listed only.
#
set -euo pipefail

MANIFEST="${TOOLS_JSON:-/opt/tools.json}"
[ -f "$MANIFEST" ] || MANIFEST="$(dirname "$0")/../tools.json"

GROUP=""
AS_JSON=0
UPDATE_MANIFEST=0

while [ $# -gt 0 ]; do
    case "$1" in
        --group) GROUP="$2"; shift 2 ;;
        --json) AS_JSON=1; shift ;;
        --update-manifest) UPDATE_MANIFEST=1; shift ;;
        -h|--help) grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "unknown arg: $1" >&2; exit 2 ;;
    esac
done

command -v jq >/dev/null || { echo "jq is required" >&2; exit 1; }

# GitHub API token is optional but avoids low rate limits.
GH_AUTH=()
[ -n "${GITHUB_TOKEN:-}" ] && GH_AUTH=(-H "Authorization: Bearer ${GITHUB_TOKEN}")

RED=$'\033[31m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'; DIM=$'\033[2m'; RST=$'\033[0m'
[ -t 1 ] || { RED=""; GREEN=""; YELLOW=""; DIM=""; RST=""; }

norm() { echo "$1" | sed 's/^v//; s/^V//' | tr -d '[:space:]'; }

latest_version() {
    # echo latest upstream version string for a tool entry (json on $1)
    local entry="$1" type repo pkg
    type=$(echo "$entry" | jq -r '.type')
    case "$type" in
        github)
            repo=$(echo "$entry" | jq -r '.repo')
            curl -fsSL ${GH_AUTH[@]+"${GH_AUTH[@]}"} "https://api.github.com/repos/${repo}/releases/latest" 2>/dev/null \
                | jq -r '.tag_name // empty' ;;
        pypi)
            pkg=$(echo "$entry" | jq -r '.pkg')
            curl -fsSL "https://pypi.org/pypi/${pkg}/json" 2>/dev/null | jq -r '.info.version // empty' ;;
        npm)
            pkg=$(echo "$entry" | jq -r '.pkg')
            curl -fsSL "https://registry.npmjs.org/${pkg}/latest" 2>/dev/null | jq -r '.version // empty' ;;
        *) echo "" ;;
    esac
}

entries=$(jq -c '.tools[]' "$MANIFEST")
[ -n "$GROUP" ] && entries=$(echo "$entries" | jq -c "select(.group==\"$GROUP\")")

results="[]"
outdated=0; checked=0

printf "%b\n" "${DIM}Checking upstream releases (manifest: $MANIFEST)...${RST}"
[ "$AS_JSON" = "1" ] || printf "\n%-20s %-16s %-16s %s\n" "TOOL" "PINNED" "LATEST" "STATUS"
[ "$AS_JSON" = "1" ] || printf "%s\n" "------------------------------------------------------------------------"

while IFS= read -r entry; do
    [ -z "$entry" ] && continue
    name=$(echo "$entry" | jq -r '.name')
    type=$(echo "$entry" | jq -r '.type')
    pinned=$(norm "$(echo "$entry" | jq -r '.pinned // ""')")

    if [ "$type" = "manual" ] || [ "$type" = "apt" ]; then
        [ "$AS_JSON" = "1" ] || printf "%-20s %-16s %-16s %b\n" "$name" "${pinned:-–}" "–" "${DIM}manual check${RST}"
        results=$(echo "$results" | jq ". + [{name:\"$name\",type:\"$type\",pinned:\"$pinned\",latest:\"\",status:\"manual\"}]")
        continue
    fi

    latest_raw=$(latest_version "$entry" || true)
    latest=$(norm "$latest_raw")
    checked=$((checked+1))

    if [ -z "$latest" ]; then
        status="unknown"; color="$YELLOW"
    elif [ -z "$pinned" ]; then
        status="unpinned"; color="$DIM"
    elif [ "$pinned" = "$latest" ]; then
        status="up-to-date"; color="$GREEN"
    else
        status="OUTDATED"; color="$RED"; outdated=$((outdated+1))
    fi

    [ "$AS_JSON" = "1" ] || printf "%-20s %-16s %-16s %b\n" "$name" "${pinned:-–}" "${latest:-?}" "${color}${status}${RST}"
    results=$(echo "$results" | jq ". + [{name:\"$name\",type:\"$type\",pinned:\"$pinned\",latest:\"$latest\",status:\"$status\"}]")

    if [ "$UPDATE_MANIFEST" = "1" ] && [ -n "$latest" ]; then
        tmp=$(mktemp)
        jq "(.tools[] | select(.name==\"$name\") | .pinned) = \"$latest\"" "$MANIFEST" > "$tmp" && mv "$tmp" "$MANIFEST"
    fi
done <<< "$entries"

if [ "$AS_JSON" = "1" ]; then
    echo "$results" | jq .
else
    printf "%s\n" "------------------------------------------------------------------------"
    printf "%b\n" "Checked ${checked} tools — ${RED}${outdated} outdated${RST}, see above."
    [ "$UPDATE_MANIFEST" = "1" ] && printf "%b\n" "${GREEN}Manifest pins updated in ${MANIFEST}.${RST}"
fi

exit 0
