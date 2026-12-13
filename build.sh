#!/usr/bin/env bash
#
# CNIT471-PiSploit — Vulnerable VM build / provisioning script
# -----------------------------------------------------------
# Course : CNIT 47100 (Purdue) — User-Generated Vulnerable VM assignment
# Target : Fresh Debian 13 (Trixie) x86_64 VM  (2 vCPU / 2048 MB / 20 GB)
# Theme  : A Raspberry Pi running RaspAP (Wi-Fi router) left exposed.
#
# >> AUTHORIZED LAB USE ONLY <<
# This script intentionally installs KNOWN-VULNERABLE software to create a
# capture-the-flag practice target on an ISOLATED lab network. Do not run it
# on production, shared, or internet-facing hosts.
#
# Intended path:
#   Foothold : RaspAP raspap-webgui 3.3.2 -> CVE-2025-50428 (cmd injection) -> www-data
#   PrivEsc  : sudo 1.9.17                -> CVE-2025-32463 (chroot)         -> root
#
# Usage: sudo ./build.sh
#
set -euo pipefail
log(){ printf '\n[+] %s\n' "$1"; }
[ "$(id -u)" -eq 0 ] || { echo "Run as root: sudo ./build.sh"; exit 1; }
export DEBIAN_FRONTEND=noninteractive

########################################
# 0. Base system + minimum-spec tooling
########################################
log "Updating base system and installing base tooling (open-vm-tools, NOT VMware Tools)"
apt-get update
# 'sudo' is REQUIRED here: a Debian netinst with a root password set does NOT
# install it, but RaspAP's installer calls sudo for nearly all of its file
# operations -- without it the installer silently fails and /var/www/html is
# never created. (Section 2 later replaces this packaged sudo with the
# intentionally vulnerable 1.9.17 build.)
apt-get install -y sudo open-vm-tools git curl wget build-essential \
                   libpam0g-dev ca-certificates nftables

log "Setting themed hostname -> raspberrypi"
hostnamectl set-hostname raspberrypi
sed -i 's/127\.0\.1\.1.*/127.0.1.1\traspberrypi/' /etc/hosts || true

########################################
# 1. FOOTHOLD — RaspAP pinned to vulnerable 3.3.2  (CVE-2025-50428)
########################################
# The RaspAP quick installer deploys the PATCHED latest release, so after it
# runs we pin the web-GUI source back to the vulnerable 3.3.2 tag.
log "Installing RaspAP via the official installer"
# NOTE: the installer is interactive by default. '-y' requests an unattended
# run; if your installer build rejects a flag, run it interactively instead:
#     curl -sL https://install.raspap.com | bash
# ...answer 'y' to each prompt, then continue from the PIN step below.
curl -sL https://install.raspap.com | bash -s -- -y -o 0 -a 0 || \
  echo "[!] Installer non-zero exit — if it did not complete, run it interactively, then continue."

log "Pinning raspap-webgui to the vulnerable tag 3.3.2"
# RaspAP's installer uses sudo internally; if it did not complete, /var/www/html
# will be missing. Fail loudly here instead of dying with a cryptic 'cd' error.
if [ ! -d /var/www/html ]; then
  echo "[x] /var/www/html not found -- RaspAP install did not complete."
  echo "    Confirm 'sudo' is installed (apt-get install -y sudo), then re-run: sudo ./build.sh"
  exit 1
fi
cd /var/www/html
git config --global --add safe.directory /var/www/html || true
git fetch --tags
git checkout -f 3.3.2
chown -R www-data:www-data /var/www/html
# Intended weak credential (enumeration step): RaspAP default web login is
# admin / secret — left UNCHANGED on purpose.
log "RaspAP default web credentials (admin/secret) left in place on purpose"

########################################
# 2. PRIVESC — vulnerable sudo 1.9.17  (CVE-2025-32463)
########################################
# Debian 13 ships a patched sudo, so compile 1.9.17 (last build before the
# 1.9.17p1 fix) over the packaged one and hold the package.
log "Building vulnerable sudo 1.9.17 from source"
cd /usr/local/src
wget -q https://www.sudo.ws/dist/sudo-1.9.17.tar.gz
tar xzf sudo-1.9.17.tar.gz
cd sudo-1.9.17
./configure --prefix=/usr --libexecdir=/usr/lib --sysconfdir=/etc \
            --with-rundir=/run/sudo --with-pam >/dev/null
make -j"$(nproc)" >/dev/null
make install >/dev/null
apt-mark hold sudo
log "sudo is now: $(/usr/bin/sudo --version | head -1)  (expect 1.9.17, NOT 1.9.17p1)"

########################################
# 3. FLAGS
########################################
log "Placing flags with required ownership / permissions"
# local.txt — low-priv (www-data) readable, mode 0644
echo 'f31b26c24f7f352fc1939b45de90fcc6' > /var/www/local.txt
chown www-data:www-data /var/www/local.txt
chmod 0644 /var/www/local.txt
# proof.txt — root only, mode 0700
echo 'd2a736581a437fe66b39fd7755558b6c' > /root/proof.txt
chown root:root /root/proof.txt
chmod 0700 /root/proof.txt

########################################
# 4. Firewall rules
########################################
log "Applying firewall rules (allow SSH + RaspAP web; default-drop inbound)"
cat >/etc/nftables.conf <<'NFT'
#!/usr/sbin/nft -f
flush ruleset
table inet filter {
  chain input {
    type filter hook input priority 0; policy drop;
    ct state established,related accept
    iif "lo" accept
    tcp dport 22 accept            # SSH
    tcp dport { 80, 443 } accept   # RaspAP web UI
    ip protocol icmp accept
  }
  chain forward { type filter hook forward priority 0; policy drop; }
  chain output  { type filter hook output  priority 0; policy accept; }
}
NFT
systemctl enable nftables
systemctl restart nftables

########################################
# 5. Cleanup (logs + bash history)
########################################
log "Truncating logs and clearing bash history"
find /var/log -type f -exec truncate -s 0 {} \; 2>/dev/null || true
rm -f /var/log/*.gz /var/log/*.[0-9] 2>/dev/null || true
cat /dev/null > /root/.bash_history 2>/dev/null || true
for H in /home/*/.bash_history; do cat /dev/null > "$H" 2>/dev/null || true; done

cat <<'DONE'

[+] Build complete.

Final manual steps before export (per assignment):
  1. Verify everything with build-guide.md §10 checklist.
  2. Capture the screenshots listed in screenshots-checklist.md.
  3. As the LAST action, clear history and power off cleanly:
        cat /dev/null > /root/.bash_history && history -c && init 0
  4. Export / snapshot the VM for submission.
DONE
