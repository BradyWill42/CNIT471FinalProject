# CNIT471 Debian VM setup

Start with a fresh Debian 13 VM on an isolated virtual network. Assign 2 vCPUs, 2048 MB of RAM and a 20 GB disk. Take a snapshot before provisioning. The existing account must be spelled `rasberrypi` and have a home under /home.

From a root console in the project folder, run `bash build.sh`. The script sets the hostname to CNIT471-lab, installs distribution packages and enables SSH. It leaves passwords, account privileges, logs and firewall rules intact. It does not remove software from earlier builds.

Verify with `hostnamectl`, `id rasberrypi`, `systemctl is-active ssh` and `dpkg-query -W open-vm-tools sudo`. Keep assessment materials and flags outside the public checkout.
