#!/usr/bin/env bash
set -euo pipefail
fail() { echo "$*" >&2; exit 1; }
(( EUID == 0 )) || fail "Run as root inside the Debian VM."
grep -qx 'ID=debian' /etc/os-release || fail "Debian required."
account=rasberrypi
id "$account" >/dev/null || fail "Existing rasberrypi account required."
home_dir=$(getent passwd "$account" | cut -d: -f6)
[[ -d "$home_dir" && "$home_dir" == /home/* && ! -L "$home_dir" ]] || fail "Check the account home directory."
apt-get update
apt-get install -y open-vm-tools openssh-server nftables
# Define the vulnerable version for CVE-2025-32463
VULN_SUDO="1.9.15p5-3"
apt-get install -y --allow-downgrades sudo=$VULN_SUDO
apt-mark hold sudo
hostnamectl set-hostname CNIT471-lab
systemctl enable --now ssh
/usr/sbin/sshd -t
echo "Setup complete. Credentials and firewall rules are unchanged."
