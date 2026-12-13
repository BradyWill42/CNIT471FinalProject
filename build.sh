#!/usr/bin/env bash
set -euo pipefail
fail() { echo "$*" >&2; exit 1; }
(( EUID == 0 )) || fail "Run as root inside the Debian VM."
grep -qx 'ID=debian' /etc/os-release || fail "Debian required."

# 1. Install libldap-2.4-2 manually (Missing dependency on Debian 13)
wget http://ftp.debian.org/debian/pool/main/o/openldap/libldap-2.4-2_2.4.57+dfsg-3+deb11u1_amd64.deb
apt-get install -y ./libldap-2.4-2_2.4.57+dfsg-3+deb11u1_amd64.deb

# 2. Remove standard sudo to avoid conflicts
apt-get remove -y --allow-change-held-packages sudo

# 3. Download and Install the Vulnerable Package
DEB_FILE="sudo-ldap_1.9.17-1_deb12_amd64.deb"
wget -N "https://github.com/sudo-project/sudo/releases/download/v1.9.17/$DEB_FILE"
apt-get install -y "./$DEB_FILE"

# 4. Lock the version to prevent updates per walkthrough.md
apt-mark hold sudo-ldap

# 5. Finalize per README.md
hostnamectl set-hostname CNIT471-lab
apt-get update && apt-get install -y open-vm-tools openssh-server nftables
systemctl enable --now ssh

echo "Provisioning finished. Verification required."
