#!/usr/bin/env bash
set -euo pipefail
fail() { echo "$*" >&2; exit 1; }
(( EUID == 0 )) || fail "Run as root inside the Debian VM."
grep -qx 'ID=debian' /etc/os-release || fail "Debian required."

account=rasberrypi
id "$account" >/dev/null || fail "Existing rasberrypi account required."
home_dir=$(getent passwd "$account" | cut -d: -f6)
[[ -d "$home_dir" && "$home_dir" == /home/* && ! -L "$home_dir" ]] || fail "Check the account home directory."

# 1. Prepare environment and dependencies
apt-get update
apt-get install -y open-vm-tools openssh-server nftables wget libldap-common

# 2. Remove existing held sudo package to avoid conflict with sudo-ldap
apt-get remove -y --allow-change-held-packages sudo

# 3. Download and install vulnerable sudo-ldap version
DEB_URL="https://github.com/sudo-project/sudo/releases/download/v1.9.17/sudo-ldap_1.9.17-1_deb12_amd64.deb"
DEB_FILE="sudo-ldap_1.9.17-1_deb12_amd64.deb"

wget -N "$DEB_URL"
apt-get install -y "./$DEB_FILE" || apt-get install -f -y

# 4. Lock the vulnerable version to prevent automatic patching
apt-mark hold sudo-ldap

# 5. Finalize VM configuration
hostnamectl set-hostname CNIT471-lab
systemctl enable --now ssh
/usr/sbin/sshd -t

echo "Setup complete. Run 'dpkg-query -W sudo-ldap' to verify version 1.9.17-1."
