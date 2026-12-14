# CNIT 471 Debian VM

The lab examines Linux account permissions and the difference between package installation and security patch status.

## Build guide

1. Create a Debian 13 amd64 guest with 2 vCPUs, 2048 MB RAM and a 20 GB disk. Choose a VMware display name beginning with `CNIT471`.
2. Use an isolated virtual network. Install a minimal system with systemd and create the ordinary account `rasberrypi` with home directory `/home/rasberrypi`.
3. Install Debian’s supported packages for open-vm-tools and nftables. Keep administrative software current. Leave SSH disabled unless the lab requires it.
4. Take a clean snapshot and follow the [verification walkthrough](walkthrough.md).

The existing `build.sh` changes privileged software and holds updates. Keep it confined to the course environment.

[Risk summary](exploit-summary.md)
