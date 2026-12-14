# Specs & Screenshots Evidence

Satisfies the assignment's **Additional Requirements** (minimum-specs proof, plus
IP address and VM name).

| Field | Value |
|---|---|
| VMware display name | `CNIT471-PiSploit` |
| Guest hostname | `rasberrypi` |
| Observed IPv4 | `44.106.43.30` |
| Platform | Debian GNU/Linux 13 (trixie), amd64 |
| Student / section | `Brady Williams`|

## Minimum-specs proof

Required maximums: 2 vCPU · 2048 MB RAM · 20 GB disk · `open-vm-tools` (not VMware Tools).

| Item | Required | Observed | Status |
|---|---|---|---|
| vCPU | 2 | 2 (`nproc`; Nutanix "2 vCPUs, 1 core per CPU") | ✅ |
| RAM | 2048 MB | 2 GiB (Nutanix); ~1.8 GiB usable (`free -h`) | ✅ |
| Disk | 20 GB | 20 GiB (Nutanix); `sda` 20G (`lsblk`) | ✅ |
| Guest tools | open-vm-tools | `open-vm-tools 2:12.5.0-2+deb13u1` | ✅ |
| VM name + IP | — | `CNIT471-PiSploit` + `44.106.43.30` (Nutanix summary) | ✅ |

**Guest specs + IP** — Figure 1 (`evidence/01-specs.png`)

![Guest specs and IP](evidence/01-specs.png)

**Hypervisor hardware + name + IP** — Figure 5 (`evidence/05-vm-hardware.png`)

![Nutanix VM summary](evidence/05-vm-hardware.png)

## Flag permission proof

| Path | Required | Observed | Status |
|---|---|---|---|
| `/home/rasberrypi/local.txt` | `rasberrypi` / `0644` | `rasberrypi rasberrypi 644` | ✅ |
| `/root/proof.txt` | `root` / `0700` | `root root 700` | ✅ |

**Flag modes** — Figure 2 (`evidence/02-flag-perms.png`)

![Flag permissions](evidence/02-flag-perms.png)

**Permission boundary** (low-priv `rasberrypi` can read `local.txt`, cannot read `/root/proof.txt`) — Figure 3 (`evidence/03-boundary.png`)

![Permission boundary](evidence/03-boundary.png)

**Hypervisor NIC / subnet** — Figure 6 (`evidence/06-network-adapter.png`)

![Network adapter](evidence/06-network-adapter.png)
