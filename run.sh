#!/usr/bin/env bash
#
# run.sh — launch the mobile pentest container with sensible defaults.
#
# Usage:
#   ./run.sh [image]            # default image: mobile-pentest:full
#   WORKSPACE=~/apks ./run.sh   # override the mounted workspace dir
#
# Mounts the current directory (or $WORKSPACE) at /workspace, forwards the
# MobSF port, and shares the host USB bus so adb / usbmuxd can reach devices.
#
set -euo pipefail

IMAGE="${1:-mobile-pentest:full}"
WORKSPACE="${WORKSPACE:-$(pwd)}"

DOCKER_ARGS=(
    -it --rm
    --hostname mobile-pentest
    -v "${WORKSPACE}:/workspace"
    -p 8000:8000        # MobSF
    -p 27042:27042      # frida
)

# USB passthrough for adb / libimobiledevice (Linux hosts only).
if [ -d /dev/bus/usb ]; then
    DOCKER_ARGS+=(--privileged -v /dev/bus/usb:/dev/bus/usb)
    echo "[i] USB passthrough enabled (Linux host)."
else
    echo "[i] No /dev/bus/usb — connect devices over TCP (adb connect / frida -H)."
fi

echo "[*] docker run ${DOCKER_ARGS[*]} ${IMAGE}"
exec docker run "${DOCKER_ARGS[@]}" "${IMAGE}"
