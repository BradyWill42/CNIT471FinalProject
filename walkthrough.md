# CNIT471 verification walkthrough

Use the VM console and keep the network isolated. Save evidence privately.

1. Run `hostnamectl`, `nproc`, `free -h` and `lsblk`. Compare with the hypervisor settings. The guest may report less usable memory than the configured 2048 MB.
2. Run `id rasberrypi` and review administrative group membership. From the root console, review `sudo -l -U rasberrypi` for unexpected grants.
3. Check `systemctl is-active ssh` and `ss -lnt`. Verify the guest is accessible only on the intended network. Review `journalctl -u ssh` for failed logins and unexpected successes.
4. Record `apt-cache policy sudo` and compare the installed package with the [Debian security tracker](https://security-tracker.debian.org/tracker/CVE-2025-32463). Distribution patches may be backported.
5. Reboot and repeat the checks. Record discrepancies before export. No live VM results are assumed.
