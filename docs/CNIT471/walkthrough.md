# VM verification walkthrough

## Access and scope

Use the isolated VMware console and the separate lab credentials described in [metadata](metadata.md). The final transcript begins with administrator access. The following checks document the guest and account boundaries. The graded discovery and exploitation sequence, attack scripts and corresponding screenshots are absent.

## 1. Establish the starting identity

Sign in as `rasberrypi` and record the output without including the password prompt in the screenshot.

```bash
id
hostname
stat -c '%n %U %G %a' "$HOME/local.txt"
test -r "$HOME/local.txt" && echo 'Local file readable'
test ! -r /root/proof.txt && echo 'Root file inaccessible'
```

The expected local owner and group are both rasberrypi, with mode 644. A negative readability result can also occur when a file is missing. Confirm existence independently in step 2. A nonzero UID alone cannot establish that an account lacks administrative privileges.

## 2. Compare the private answer files

Use a separate authorized root console. From the private directory containing the two instructor answer files, run these read-only comparisons.

```bash
stat -c '%n %U %G %a' /home/rasberrypi/local.txt /root/proof.txt
cmp local.txt /home/rasberrypi/local.txt && echo 'Local answer matches'
cmp proof.txt /root/proof.txt && echo 'Root answer matches'
```

The final screenshot shows mode 700 and root ownership for proof.txt. The two comparison messages are still needed to establish that these archive copies match the guest byte for byte. Keep the flag values out of learner-facing screenshots.

## 3. Review the package evidence

Use the administrator console to reproduce the system inventory.

```bash
cat /etc/os-release
dpkg --print-architecture
dpkg-query -W -f='${Package} ${Version} ${Status}\\n' open-vm-tools nftables
apt-get check
dpkg --audit
```

Compare the results with the [recorded output](report.md). The supplied dependency check finished successfully. The audit produced no diagnostics. Neither test measures software security.

## 4. Check containment and persistence

Inspect VMware’s adapter settings before connecting the guest. From the console, compare `ip -brief address`, `ip route`, `ip -6 route` and `nft list ruleset` with the approved lab design. Do not infer isolation from an IP address. If SSH was requested, record the result of `systemctl is-active ssh`. Repeat after reboot and retain dated screenshots.

## MITRE alignment

The proposed path maps to **TA0004 Privilege Escalation / T1068 Exploitation for Privilege Escalation**. A separate root login during setup cannot demonstrate this technique. See the [mapping and evidence limits](mitre.md).

## Lessons

- A package record may remain after removal. Use the installed-state field to interpret version listings.
- A held package can miss security updates. Dependency consistency and patch status answer different questions.
- File modes describe permissions on a file. Parent directory access also affects whether an account can read it.
- A root prompt documents an identity. Evidence of a privilege transition must also establish the starting identity and how it changed.
