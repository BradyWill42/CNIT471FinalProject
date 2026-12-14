# CNIT 471 VM evidence report

**Guest** `rasberrypi` · **Observed IPv4** `44.106.43.30` · **Platform** Debian GNU/Linux 13 (trixie), amd64

**VMware display name** [enter the name from VMware, beginning with CNIT471]  
**Student and section** [enter before submission]

## Results

The final build reached its success message after the package dependency check. The subsequent audit printed no errors. The screenshot supports the installed package inventory and both flag modes. It does not show the VMware hardware settings, network isolation or an account gaining root access.

| Component | Observed result | Interpretation |
|---|---|---|
| open-vm-tools | 2:12.5.0-2+deb13u1 | Required guest tools installed |
| nftables | 1.1.3-1 | Installed. Effective rules unverified |
| sudo-ldap | 1.9.17-1, hold ok installed | Installed and held |
| sudo | Installed (none) | A version still appears in the local package database |
| apt-get check | Completed before the success banner | No broken dependency reported |
| dpkg --audit | No text before the next prompt | No audit issue reported |

The earlier APT refusal concerned a held package. The later inventory establishes the final state. It does not establish which intermediate action changed that state.

## File evidence

| Path | Owner | Group | Mode | Rubric |
|---|---|---|---|---|
| /home/rasberrypi/local.txt | rasberrypi | rasberrypi | 0644 | Matches |
| /root/proof.txt | root | root | 0700 | Matches |

The console displays 644 and 700 without the leading octal zero. The reviewed script checks access before the summary. The screenshot is consistent with those checks completing. Independent comparison with the archived answers remains pending.

## Screenshot register

Add the original images under evidence and embed them here. The [console excerpts](evidence/console.txt) are transcriptions for reference.

| Figure | Caption and required view | Status |
|---|---|---|
| 1 | VMware inventory and hardware settings showing the CNIT471-prefixed name, 2 total vCPUs, 2048 MB RAM and 20 GB disk capacity. | Original needed |
| 2 | Final build summary showing rasberrypi, 44.106.43.30, open-vm-tools, flag modes and completed dependency check. | Seen in chat. Attach original |
| 3 | Follow-up package review showing installed state, active hold and the return to the prompt after the audit. | Transcript available. Capture image |
| 4 | VMware adapter settings and effective firewall rules documenting isolation. | Pending |
| 5 | Account identity and file access checks after reboot, with flag contents omitted. | Pending |
| 6 | Assessed session documenting the starting identity and any demonstrated change of privilege. | No demonstration supplied |

## Conclusion

The observed build satisfies the guest-tools and displayed flag-permission criteria. Hardware limits and the display name require hypervisor evidence. The recorded address is outside RFC 1918 private ranges, which alone does not prove external reachability. Keep the guest isolated while the network configuration remains unverified. Reboot and fresh-import results have not been recorded.
