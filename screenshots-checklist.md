# CNIT471-PiSploit — Required Screenshots

Fill in the two header fields and attach each screenshot below. This document
satisfies the assignment's "Additional Requirements" (proof of minimum specs,
plus IP address and VM name).

| Field | Value |
|-------|-------|
| VM name | `CNIT471-PiSploit` |
| VM IP address | `__________________` (fill in) |

## Minimum-specs proof

- [ ] **vCPU = 2** — Nutanix VM config page, or guest `nproc` / `lscpu`
- [ ] **RAM = 2048 MB** — Nutanix VM config page, or guest `free -h`
- [ ] **Disk = 20 GB** — Nutanix VM config page, or guest `lsblk`
- [ ] **open-vm-tools installed (not VMware Tools)** — guest `dpkg -l | grep open-vm-tools`
- [ ] **VM name + IP together** — one screenshot showing both (e.g. guest
      `hostname -I` beside the Nutanix VM name, or the Nutanix VM summary)

## Exploit-path proof (for the walkthrough)

- [ ] RaspAP login page / successful login with `admin:secret`
- [ ] `www-data` shell from the foothold (CVE-2025-50428)
- [ ] `cat /var/www/local.txt` (user flag)
- [ ] `sudo --version` showing 1.9.17 (vulnerable)
- [ ] root shell from the privesc (CVE-2025-32463)
- [ ] `cat /root/proof.txt` (root flag)

## Flag permission proof

- [ ] `stat -c '%a %U:%G' /var/www/local.txt` → `644 www-data:www-data`
- [ ] `stat -c '%a %U:%G' /root/proof.txt` → `700 root:root`
