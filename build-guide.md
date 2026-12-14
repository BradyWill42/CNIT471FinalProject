# Build Guide

Baseline build steps for the Debian 13 guest. This covers the VM, the account, the
guest tooling, the flags and isolation. The vulnerable-software step is handled by
your own `build.sh` and is **not** reproduced here — keep that script confined to
the isolated course environment.

## 1. Allocate the VM

Create a VMware/Nutanix guest from a Debian 13 amd64 image verified against
Debian's signed checksums. Give it a display name beginning with `CNIT471`

| Setting | Value |
|---|---:|
| Virtual CPUs | 2 |
| Memory | 2048 MB |
| Virtual disk | 20 GB |

Use a private/host-only virtual switch with no external uplink. Avoid bridged
adapters and inbound forwarding.

## 2. Install Debian

Install a minimal system with standard utilities and systemd. Set the hostname to
`rasberrypi` and create the ordinary user with the same spelling and home
`/home/rasberrypi`. Assign a separate lab-only credential and confirm the account
has no administrative role. Eject the ISO, reboot, and take a clean snapshot.

## 3. Baseline packages

Install Debian's supported packages:

```
apt-get update
apt-get install -y open-vm-tools nftables
```

`open-vm-tools` (not VMware Tools) satisfies the spec requirement. Leave SSH
disabled unless the lab requires it (console verification needs no SSH service).

## 4. Flags

Place the two flag files with the required ownership and modes:

| Flag | Location | Owner | Mode |
|---|---|---|---|
| Low-priv | `/home/rasberrypi/local.txt` | `rasberrypi` | `0644` |
| Root | `/root/proof.txt` | `root` | `0700` |

Each file contains a single unique 32-character lowercase MD5 value, and the two
values differ. Confirm the low-priv account can read `local.txt` and cannot read
`/root/proof.txt`.

## 5. Vulnerable software

Handled by your `build.sh` and documented in the [exploit summary](exploit-summary.md)
and [walkthrough](walkthrough.md). Not reproduced in this guide.

## 6. Confirm and export

Check the virtual adapter settings and the effective firewall policy (installing
`nftables` alone does not apply rules). Clean up logs and bash history. Shut down
cleanly, export, and verify the import with its adapter isolated. Record the result
in [evidence-report.md](evidence-report.md).
