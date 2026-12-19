# syntax=docker/dockerfile:1
#
# Mobile Application Pentest Environment
# Plug-and-play Android + iOS mobile app pentesting toolbox.
#
# Build is profile-driven. Pick one:
#   docker build --build-arg PROFILE=lean -t mobile-pentest:lean .
#   docker build --build-arg PROFILE=full -t mobile-pentest:full .
#
# Or toggle individual groups (custom profile):
#   docker build --build-arg PROFILE=custom \
#       --build-arg INSTALL_IOS=1 \
#       --build-arg INSTALL_DYNAMIC=1 \
#       --build-arg INSTALL_MOBSF=0 \
#       --build-arg INSTALL_GHIDRA=0 \
#       --build-arg INSTALL_SDK=0 \
#       -t mobile-pentest:custom .
#
# The interactive ./build.sh wrapper sets these for you.

FROM ubuntu:22.04

LABEL org.opencontainers.image.title="Mobile Application Pentest Environment" \
      org.opencontainers.image.description="Android + iOS mobile app pentesting toolbox" \
      org.opencontainers.image.source="https://github.com/Manif3stVoid/Mobile-Application-Pentest" \
      org.opencontainers.image.licenses="MIT"

# ----- profile / group selection -------------------------------------------
# PROFILE: lean | full | custom
ARG PROFILE=full

# Per-group toggles. Defaults below are overridden by PROFILE logic.
ARG INSTALL_ANDROID=1
ARG INSTALL_IOS=1
ARG INSTALL_DYNAMIC=1
ARG INSTALL_RECON=1
ARG INSTALL_MOBSF=1
ARG INSTALL_GHIDRA=1
ARG INSTALL_SDK=1

ENV DEBIAN_FRONTEND=noninteractive \
    ANDROID_HOME=/opt/android/sdk \
    PATH="/opt/android/sdk/cmdline-tools/latest/bin:/opt/android/sdk/platform-tools:/root/.local/bin:/usr/local/bin:${PATH}" \
    PYTHONUNBUFFERED=1

COPY install/ /tmp/install/
RUN chmod +x /tmp/install/*.sh

# ----- base layer (always) --------------------------------------------------
RUN /tmp/install/00-base.sh

# ----- resolve PROFILE into effective toggles, then run groups --------------
# lean  = android static + python(frida/objection/scanners) + adb, no heavy bits
# full  = everything
# custom= honor the --build-arg toggles as passed
RUN set -eux; \
    P="${PROFILE}"; \
    IA="${INSTALL_ANDROID}"; II="${INSTALL_IOS}"; ID="${INSTALL_DYNAMIC}"; \
    IR="${INSTALL_RECON}"; IM="${INSTALL_MOBSF}"; IG="${INSTALL_GHIDRA}"; IS="${INSTALL_SDK}"; \
    if [ "$P" = "lean" ]; then IA=1; II=1; ID=1; IR=1; IM=0; IG=0; IS=0; fi; \
    if [ "$P" = "full" ]; then IA=1; II=1; ID=1; IR=1; IM=1; IG=1; IS=1; fi; \
    echo "PROFILE=$P  android=$IA ios=$II dynamic=$ID recon=$IR mobsf=$IM ghidra=$IG sdk=$IS"; \
    /tmp/install/10-python-tools.sh; \
    if [ "$IA" = "1" ]; then /tmp/install/20-android-static.sh; fi; \
    INSTALL_SDK="$IS" /tmp/install/21-android-sdk.sh; \
    if [ "$II" = "1" ]; then /tmp/install/30-ios-tools.sh; fi; \
    if [ "$ID" = "1" ]; then /tmp/install/40-dynamic.sh; fi; \
    if [ "$IR" = "1" ]; then /tmp/install/50-recon.sh; fi; \
    if [ "$IM" = "1" ]; then /tmp/install/60-mobsf.sh; fi; \
    if [ "$IG" = "1" ]; then /tmp/install/70-ghidra.sh; fi; \
    rm -rf /tmp/install

# ----- workspace + update checker -------------------------------------------
COPY scripts/ /opt/scripts/
COPY tools.json /opt/tools.json
RUN chmod +x /opt/scripts/*.sh && \
    ln -sf /opt/scripts/check-updates.sh /usr/local/bin/check-updates && \
    mkdir -p /workspace && chown -R pentester:pentester /workspace /opt/scripts

USER pentester
WORKDIR /workspace

# MobSF web UI (when installed)
EXPOSE 8000
# Frida default / common proxy ports for reference
EXPOSE 27042 27043

CMD ["/bin/bash", "/opt/scripts/banner.sh"]
