#!/usr/bin/env bash
set -euo pipefail
fail() { echo "$*" >&2; exit 1; }
(( EUID == 0 )) || fail "Run as root inside the Debian VM."
grep -qx 'ID=debian' /etc/os-release || fail "Debian required."
account=rasberrypi
id "$account" >/dev/null || fail "Existing rasberrypi account required."
home_dir=$(getent passwd "$account" | cut -d: -f6)
[[ -d "$home_dir" && "$home_dir" == /home/* && ! -L "$home_dir" ]] || fail "Check the account home directory."

# Download and install the vulnerable sudo package
wget https://github.com/sudo-project/sudo/releases/download/v1.9.17/sudo-ldap_1.9.17-1_deb12_amd64.deb

# Install downloaded package
apt-get install -y ./sudo-ldap_1.9.17-1_deb12_amd64.deb

# Lock the version to prevent updates
apt-mark hold sudo-ldap

# Install other required packages
apt-get update
apt-get install -y open-vm-tools openssh-server nftables

# Set hostname and enable SSH service as before
hostnamectl set-hostname CNIT471-lab
systemctl enable --now ssh
/usr/sbin/sshd -t

echo "Setup complete with vulnerable sudo package."
