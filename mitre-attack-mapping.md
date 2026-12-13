# CNIT471-PiSploit — MITRE ATT&CK Alignment

Mapping of the intended exploit path to MITRE ATT&CK (Enterprise) tactics and
techniques.

| Stage | Tactic | Technique (ID) | How it appears on this box |
|-------|--------|----------------|----------------------------|
| Recon | Reconnaissance | Active Scanning (T1595) | Port/host scan of the target |
| Discovery | Discovery | Network Service Discovery (T1046) | Finding SSH + the RaspAP web service |
| Initial Access | Initial Access | Exploit Public-Facing Application (T1190) | RaspAP `raspap-webgui` management UI |
| Initial Access | Initial Access | Valid Accounts: Default Accounts (T1078.001) | RaspAP default login `admin`/`secret` |
| Execution | Execution | Command and Scripting Interpreter: Unix Shell (T1059.004) | CVE-2025-50428 command injection → `www-data` shell |
| Privilege Escalation | Privilege Escalation | Exploitation for Privilege Escalation (T1068) | CVE-2025-32463 sudo `--chroot` → root |
| Privilege Escalation (alt) | Privilege Escalation | Abuse Elevation Control Mechanism: Sudo and Sudo Caching (T1548.003) | RaspAP `sudoers` drop-in for `www-data` |
| Collection | Collection | Data from Local System (T1005) | Reading `local.txt` and `proof.txt` |

## Primary techniques

- **T1190 — Exploit Public-Facing Application:** the foothold is a
  network-reachable web application (RaspAP) vulnerable to command injection.
- **T1059.004 — Unix Shell:** the injected payload executes through the shell as
  the web-server user.
- **T1068 — Exploitation for Privilege Escalation:** the intended root path
  abuses a vulnerable local `sudo` binary.
