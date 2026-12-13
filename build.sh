#!/usr/bin/env bash
set -euo pipefail
fail() { echo "$*" >&2; exit 1; }
(( EUID == 0 )) || fail "Run as root inside the Debian VM."
grep -qx 'ID=debian' /etc/os-release || fail "Debian required."
account=rasberrypi
id "$account" >/dev/null || fail "Existing rasberrypi account required."
home_dir=$(getent passwd "$account" | cut -d: -f6)
[[ -d "$home_dir" && "$home_dir" == /home/* && ! -L "$home_dir" ]] || fail "Check the account home directory."

# Install dependencies and other required tools
apt-get update
apt-get install -y open-vm-tools openssh-server nftables wget wget libldap-common

# Remove the conflicting standard sudo package first
apt-get remove -y sudo

# Download the vulnerable sudo-ldap package
DEB_FILE="sudo-ldap_1.9.17-1_deb12_amd64.deb"
wget -N "https://github.com/sudo-project/sudo/releases/download/v1.9.17/$DEB_FILE"

# Force install to handle the libldap-2.4-2 dependency mismatch on Debian 13
# Note: You may need to manually fetch libldap-2.4-2 if trixie repositories lack it
apt-get install -y "./$DEB_FILE" || apt-get install -f -y

# Lock the version to prevent the system from "fixing" it with a patched version
apt-mark hold sudo-ldap

hostnamectl set-hostname CNIT471-lab
systemctl enable --now ssh
/usr/sbin/sshd -t
echo "Setup complete. Verify with 'dpkg -l | grep sudo'."
