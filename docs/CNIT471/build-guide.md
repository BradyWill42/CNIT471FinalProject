# Debian 13 VM build guide

## Scope

The assessed guest is an amd64 Debian 13 system named `rasberrypi`. Its final package inventory appears in the [report](report.md). The included [build.sh](build.sh) prepares a separate reference guest with Debian’s supported sudo package. It does not reproduce the held package configuration. Keep the assessed snapshot intact.

## 1. Allocate the VM

Create a new VMware guest using a Debian 13 amd64 installation image verified against Debian’s signed checksums. Record the image name and VMware version in [metadata](metadata.md). Use a VMware display name beginning with CNIT471, for example `CNIT471-rasberrypi`. The display name is separate from the Debian hostname.

| Setting | Value | Reason |
|---|---:|---|
| Total virtual CPUs | 2 | One socket with two cores is sufficient |
| Memory | 2048 MB | Use the configured value shown by VMware |
| Virtual disk | 20 GB | Record virtual capacity, independent of host file size |

These exact values meet the maximums on page 1 and minimums on page 2. Capture the settings with the VM name visible. Use a private virtual switch without an external uplink. Avoid bridged adapters and inbound forwarding.

## 2. Install Debian

Install a minimal system with standard utilities and systemd. Set the hostname to `rasberrypi` and create the ordinary user with the same spelling. Assign separate lab-only credentials. Verify that the account has no administrative role. Enable a root console for setup. Eject the ISO, reboot and take a clean snapshot.

## 3. Prepare the reference build

Provide access to a trusted Debian mirror during setup. Copy only build.sh, local.txt and proof.txt to a root-owned directory under /root with mode 0700. Use the root console. The example assumes the directory shown below.

```bash
cd /root/CNIT471FinalProject
bash -n build.sh
bash build.sh
```

The script checks Debian, systemd, account ownership and both flag files. It requests open-vm-tools, nftables and sudo. It checks sudoers syntax and uses an administrator-initiated identity test. The optional argument `--enable-ssh` requests OpenSSH. Console verification requires no SSH service. Omitting the argument leaves existing SSH settings unchanged.

## 4. Confirm the result

The script installs proof.txt for root with mode 0700 and local.txt for rasberrypi with mode 0644. It compares file contents and tests readability from the ordinary account. A conflicting destination stops the build. Preserve the error and inspect the snapshot before retrying.

Disconnect temporary mirror access. Check the virtual adapters and effective firewall policy. Installing nftables alone does not apply a policy. Repeat the [verification walkthrough](walkthrough.md) after reboot. Record any changed address.

## 5. Prepare the review copy

Keep evidence outside the guest. Check that the learner copy contains no answer archive, private setup files or personal credentials. Preserve the original assessment records. Shut down cleanly, export a copy and verify the import with its adapter isolated. Record the actual import result in the report.
