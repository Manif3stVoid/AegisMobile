#!/usr/bin/env bash
#
# build.sh — interactive (or flag-driven) builder for the mobile pentest image.
# Asks the user which profile / tool groups to install, then runs docker build.
#
# Interactive:   ./build.sh
# Non-interactive:
#   ./build.sh --profile lean
#   ./build.sh --profile full --tag mobile-pentest:full
#   ./build.sh --profile custom --android 1 --ios 1 --dynamic 1 \
#              --recon 1 --mobsf 0 --ghidra 0 --sdk 0
#
set -euo pipefail
cd "$(dirname "$0")"

IMAGE_TAG=""
PROFILE=""
A=1; I=1; D=1; R=1; M=1; G=1; S=1   # custom toggle defaults

while [ $# -gt 0 ]; do
    case "$1" in
        --profile) PROFILE="$2"; shift 2 ;;
        --tag) IMAGE_TAG="$2"; shift 2 ;;
        --android) A="$2"; shift 2 ;;
        --ios) I="$2"; shift 2 ;;
        --dynamic) D="$2"; shift 2 ;;
        --recon) R="$2"; shift 2 ;;
        --mobsf) M="$2"; shift 2 ;;
        --ghidra) G="$2"; shift 2 ;;
        --sdk) S="$2"; shift 2 ;;
        -h|--help) grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "unknown arg: $1" >&2; exit 2 ;;
    esac
done

ask_yn() { # prompt default  -> echoes 1/0
    local prompt="$1" def="$2" ans
    read -r -p "  $prompt [$([ "$def" = 1 ] && echo Y/n || echo y/N)]: " ans || true
    ans="${ans:-$def}"
    case "$ans" in y|Y|1|yes) echo 1 ;; *) echo 0 ;; esac
}

if [ -z "$PROFILE" ]; then
    echo "=============================================="
    echo "  Mobile Pentest Environment — image builder"
    echo "=============================================="
    echo
    echo "  Choose a profile:"
    echo "    1) lean    ~2GB  Android static + Frida/objection + scanners + adb"
    echo "    2) full    ~6GB+ everything (MobSF, Ghidra, full SDK, all iOS/dynamic)"
    echo "    3) custom  pick tool groups yourself"
    echo
    read -r -p "  Selection [1/2/3] (default 2): " sel
    case "${sel:-2}" in
        1) PROFILE="lean" ;;
        3) PROFILE="custom" ;;
        *) PROFILE="full" ;;
    esac
fi

BUILD_ARGS=(--build-arg "PROFILE=${PROFILE}")

if [ "$PROFILE" = "custom" ]; then
    echo
    echo "  Custom profile — choose tool groups:"
    A=$(ask_yn "Android static (apktool, jadx, dex2jar, smali)" "$A")
    I=$(ask_yn "iOS tools (libimobiledevice, ipatool, frida-ios-dump, bagbak, fsmon)" "$I")
    D=$(ask_yn "Dynamic/instrumentation (radare2, drozer, house, medusa, RMS, frida-server)" "$D")
    R=$(ask_yn "Recon/scanners (nuclei, semgrep, mvt, trufflehog, apkleaks)" "$R")
    M=$(ask_yn "MobSF web framework (large)" "$M")
    G=$(ask_yn "Ghidra reverse-engineering suite (large)" "$G")
    S=$(ask_yn "Full Android SDK / build-tools (large)" "$S")
    BUILD_ARGS+=(
        --build-arg "INSTALL_ANDROID=${A}"
        --build-arg "INSTALL_IOS=${I}"
        --build-arg "INSTALL_DYNAMIC=${D}"
        --build-arg "INSTALL_RECON=${R}"
        --build-arg "INSTALL_MOBSF=${M}"
        --build-arg "INSTALL_GHIDRA=${G}"
        --build-arg "INSTALL_SDK=${S}"
    )
fi

[ -z "$IMAGE_TAG" ] && IMAGE_TAG="mobile-pentest:${PROFILE}"

echo
echo "  Building image '${IMAGE_TAG}' (profile: ${PROFILE})"
echo "  docker build ${BUILD_ARGS[*]} -t ${IMAGE_TAG} ."
echo
docker build "${BUILD_ARGS[@]}" -t "${IMAGE_TAG}" .

echo
echo "  Done. Launch it with:"
echo "    ./run.sh ${IMAGE_TAG}"
