#!/usr/bin/env bash
# CNIT471-PiSploit — post-build verification
# One screenshot-ready proof of specs, version pins, and flag permissions.
# Run as root on the built box:  bash verify.sh
set +e

echo "================ CNIT471-PiSploit verification ================"
echo "VM name : CNIT471-PiSploit"
echo "Hostname: $(hostname)"
echo "IP      : $(hostname -I)"
echo
echo "---- minimum specs ----"
echo "vCPU    : $(nproc)"
echo "RAM     : $(free -h | awk '/Mem/{print $2}')"
echo "Disk    :"
lsblk -d -o NAME,SIZE | grep -v loop | sed 's/^/          /'
echo
echo "---- guest tools ----"
if dpkg -l 2>/dev/null | grep -q '^ii.*open-vm-tools'; then
  echo "open-vm-tools: installed  (good)"
else
  echo "open-vm-tools: MISSING"
fi
if dpkg -l 2>/dev/null | grep -qi 'vmware-tools'; then
  echo "VMware Tools : PRESENT  (bad -- should be absent)"
else
  echo "VMware Tools : absent   (good)"
fi
echo
echo "---- foothold pin (expect 3.3.2) ----"
echo "raspap-webgui: $(git -C /var/www/html describe --tags 2>/dev/null || echo 'NOT FOUND')"
echo
echo "---- privesc (expect 1.9.17, NOT 1.9.17p1) ----"
sudo --version 2>/dev/null | head -1
echo
echo "---- flags (expect 644 www-data:www-data / 700 root:root) ----"
stat -c '%a %U:%G  %n' /var/www/local.txt /root/proof.txt 2>/dev/null
echo "=============================================================="
