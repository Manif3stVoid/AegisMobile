#!/usr/bin/env bash
# Base system packages + language runtimes shared by every profile.
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y --no-install-recommends \
    ca-certificates curl wget git unzip zip xz-utils p7zip-full \
    build-essential pkg-config \
    python3 python3-pip python3-venv python3-dev \
    openjdk-17-jdk-headless \
    ruby ruby-dev \
    nodejs npm \
    file jq tree less vim nano \
    libusb-1.0-0-dev libssl-dev libffi-dev \
    sqlite3 \
    usbutils \
    netcat-openbsd dnsutils iputils-ping \
    sudo gnupg lsb-release

# Make "python" available and pip modern.
ln -sf /usr/bin/python3 /usr/local/bin/python || true
python3 -m pip install --no-cache-dir --upgrade --break-system-packages pip setuptools wheel 2>/dev/null \
    || python3 -m pip install --no-cache-dir --upgrade pip setuptools wheel

# A non-root pentester user with passwordless sudo.
useradd -m -s /bin/bash -G sudo pentester
echo "pentester ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/pentester
chmod 0440 /etc/sudoers.d/pentester

apt-get clean
rm -rf /var/lib/apt/lists/*
echo "[+] base done"
