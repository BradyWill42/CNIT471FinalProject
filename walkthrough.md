# VM verification walkthrough

Use the isolated VM console.

1. Compare the guest resources with VMware settings. Confirm that open-vm-tools is installed.
2. Check that the ordinary account can read its local flag and cannot read the root flag. The expected modes are 0644 and 0700 respectively.
3. Review the virtual adapters and active firewall policy. Confirm that only required services are running.
4. Reboot and repeat the checks before export.

## MITRE ATT&CK alignment

The scenario maps to [T1068, Exploitation for Privilege Escalation](https://attack.mitre.org/techniques/T1068/), under Privilege Escalation. It concerns a software flaw that could grant a local account higher privileges.

## Lessons

File ownership and directory access both affect readability. A successful package installation does not establish patch status. Check the distribution’s security advisory for the installed revision.
