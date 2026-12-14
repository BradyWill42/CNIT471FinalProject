# MITRE ATT&CK Alignment

Enterprise matrix, Linux platform. The box's intended path maps to the following
tactics and techniques.

| Stage | Tactic | Technique (ID) | Where it appears on this box |
|---|---|---|---|
| Initial access | Initial Access | [Valid Accounts: Local Accounts (T1078.003)](https://attack.mitre.org/techniques/T1078/003/) | Entry as the low-privilege `rasberrypi` account |
| Privilege escalation | [Privilege Escalation (TA0004)](https://attack.mitre.org/tactics/TA0004/) | [Exploitation for Privilege Escalation (T1068)](https://attack.mitre.org/techniques/T1068/) | sudo 1.9.17 / CVE-2025-32463 → root |
| Privilege escalation | Privilege Escalation | [Abuse Elevation Control Mechanism: Sudo and Sudo Caching (T1548.003)](https://attack.mitre.org/techniques/T1548/003/) | sudo is the abused mechanism |
| Collection | Collection | [Data from Local System (T1005)](https://attack.mitre.org/techniques/T1005/) | Reading `local.txt` and `proof.txt` |

## Primary technique

**T1068 — Exploitation for Privilege Escalation.** The intended root path abuses a
vulnerable local `sudo` binary (CVE-2025-32463): a local user exploits sudo's
handling of an untrusted filesystem context under the `--chroot` option to execute
code as root. No entry in `sudoers` is required.

## Defensive note

For detection and review, correlate account identity, process ancestry and
timestamps in retained audit logs; separate legitimate provisioning activity from
an assessed session; and verify package provenance and patch status against a
version string rather than trusting the version alone.
