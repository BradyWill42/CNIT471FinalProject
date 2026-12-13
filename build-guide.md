# CNIT471-PiSploit — Build Guide

**Box name:** `CNIT471-PiSploit`
**Internal hostname:** `raspberrypi`
**Base OS:** Debian 13 (Trixie) x86_64
**Theme:** A Raspberry Pi running RaspAP (Wi-Fi access-point software) left exposed on the network.
**Difficulty:** Easy–Medium · **Flags:** 2 (user + root)

> Authorized lab use only. This guide builds an intentionally vulnerable VM for
> the CNIT 47100 assignment. Keep it on an isolated lab network.

## 1. Exploit chain at a glance

| Stage | Component | Version | CVE | Published | Result |
|-------|-----------|---------|-----|-----------|--------|
| Foothold | RaspAP `raspap-webgui` | 3.3.2 | CVE-2025-50428 | 2025-08-27 | shell as `www-data` → `local.txt` |
| PrivEsc | `sudo` | 1.9.17 | CVE-2025-32463 | 2025-06-30 | root → `proof.txt` |

Both CVEs are inside the required 18-month window (as of Dec 2026).

## 2. Virtual machine (Nutanix AHV)

Created on the CNIT471 Nutanix cluster:

- **VM name:** `CNIT471-PiSploit` (must start with `CNIT471`)
- **vCPU:** 2 (2 vCPUs × 1 core)
- **RAM:** 2048 MB (2 GiB)
- **Disk:** 20 GiB, SCSI
- **Install media:** Debian 13.6.0 netinst ISO on a SATA CD-ROM
- **NIC:** lab subnet (CNIT471WLG043 Public, VLAN 743)
- **Boot:** Legacy BIOS
- **Guest tools:** `open-vm-tools` installed *inside* the guest — **not** VMware Tools

## 3. Base OS install

Debian 13 text installer:

- Hostname `raspberrypi`; leave the domain blank.
- Set a root password; create one low-priv user.
- Partitioning: *Guided – use entire disk → all files in one partition*.
- **No Debian blend.**
- Software selection: **SSH server + standard system utilities only** (no desktop).

After first boot, eject the ISO (Nutanix → VM → Update → remove CD-ROM) so the
VM boots from disk.

## 4. Provisioning

Copy `build.sh` to the VM and run it as root. The box needs **outbound internet
during the build** (to fetch packages, the RaspAP installer, and the sudo
source). You can also perform §5–§9 by hand.

```
sudo ./build.sh
```

## 5. Base tooling + hostname

> A Debian netinst with a root password set (per §3) does **not** install `sudo`.
> RaspAP's installer (§6) needs it, so install it here. Run these as root (or the
> commands below fail on the missing `sudo` binary).

```
apt update
apt install -y sudo open-vm-tools git curl wget build-essential libpam0g-dev nftables
hostnamectl set-hostname raspberrypi
```

`open-vm-tools` satisfies the guest-tools requirement; confirm VMware Tools is
**not** installed.

## 6. Foothold component — RaspAP 3.3.2 (CVE-2025-50428)

RaspAP's quick installer deploys the patched latest release, so install it, then
**pin the web GUI to the vulnerable `3.3.2` tag**:

```
curl -sL https://install.raspap.com | bash      # answer y to prompts
cd /var/www/html
sudo git fetch --tags
sudo git checkout -f 3.3.2
sudo chown -R www-data:www-data /var/www/html
```

Leave the RaspAP default web login **`admin` / `secret`** unchanged — that
default credential is the intended enumeration step. A real Wi-Fi adapter is not
required; the vulnerable `includes/hostapd.php` code path is reachable from the
web UI regardless.

> If the GUI misbehaves after the downgrade, re-run RaspAP's config step
> (`sudo installers/common.sh` from the checked-out tree) so the config matches
> the 3.3.2 code.

## 7. Privilege-escalation component — sudo 1.9.17 (CVE-2025-32463)

Debian 13 ships a patched sudo, so compile **1.9.17** (the last release before
the `1.9.17p1` fix) over the packaged binary and pin the package:

```
cd /usr/local/src
sudo wget https://www.sudo.ws/dist/sudo-1.9.17.tar.gz
sudo tar xzf sudo-1.9.17.tar.gz && cd sudo-1.9.17
sudo ./configure --prefix=/usr --libexecdir=/usr/lib --sysconfdir=/etc --with-rundir=/run/sudo --with-pam
sudo make && sudo make install
sudo apt-mark hold sudo
sudo --version          # must read 1.9.17, NOT 1.9.17p1
```

## 8. Flags

```
# user flag — www-data readable, 0644
echo 'f31b26c24f7f352fc1939b45de90fcc6' | sudo tee /var/www/local.txt
sudo chown www-data:www-data /var/www/local.txt
sudo chmod 0644 /var/www/local.txt

# root flag — root only, 0700
echo 'd2a736581a437fe66b39fd7755558b6c' | sudo tee /root/proof.txt
sudo chown root:root /root/proof.txt
sudo chmod 0700 /root/proof.txt
```

(The two MD5 values are also provided as `local.txt` / `proof.txt` in this package.)

## 9. Firewall + cleanup

Firewall (nftables): allow SSH + RaspAP web, default-drop the rest inbound (see
the ruleset written by `build.sh`). Then clean up:

```
sudo find /var/log -type f -exec truncate -s 0 {} \;
sudo rm -f /var/log/*.gz /var/log/*.[0-9]
```

As the **last** action before export (per assignment), clear history and power
off cleanly:

```
cat /dev/null > /root/.bash_history && history -c && init 0
```

## 10. Verification checklist

- [ ] `nproc` = 2 · `free -h` ≈ 2 GiB · `lsblk` shows a 20 GiB disk
- [ ] `dpkg -l | grep open-vm-tools` present; VMware Tools absent
- [ ] RaspAP web UI reachable on port 80 from the attacker host; `admin:secret` logs in
- [ ] `git -C /var/www/html describe --tags` → `3.3.2`
- [ ] `sudo --version` → `1.9.17` (not `p1`)
- [ ] `stat -c '%a %U:%G' /var/www/local.txt` → `644 www-data:www-data`
- [ ] `stat -c '%a %U:%G' /root/proof.txt` → `700 root:root`
- [ ] Both exploit chains reproduce end-to-end (see `walkthrough.md`)
- [ ] Logs truncated; bash history cleared
