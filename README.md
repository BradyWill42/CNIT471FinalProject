# CNIT 471 — Vulnerable VM Submission

A Debian 13 guest built for the CNIT 471 User-Generated Vulnerable VM assignment
(OffSec UGC format). Two-flag design: a low-privilege foothold flag, and a root
flag reached through a local privilege-escalation vulnerability.

## Deliverables

| Rubric deliverable | File | Status |
|---|---|---|
| Brief summary of the exploit path | [exploit-summary.md](exploit-summary.md)
| Build guide (Markdown) | [build-guide.md](build-guide.md) 
| MITRE ATT&CK alignment | [mitre.md](mitre.md) 
| Specs / screenshots evidence (IP + VM name) | [evidence-report.md](evidence-report.md)
| Flags + contents (.txt) | [local.txt](local.txt), [proof.txt](proof.txt) 
| Build script | [build.sh](build.sh) 
| **Walkthrough (full attack, scripts, screenshots)** | [walkthrough.md](walkthrough.md)

## Box at a glance

| Field | Value |
|---|---|
| Base OS | Debian GNU/Linux 13 (trixie), amd64 |
| Hostname | `rasberrypi` |
| VMware display name | `CNIT471-PiSploit` |
| Flags | 2 — low-priv `/home/rasberrypi/local.txt` (0644), root `/root/proof.txt` (0700) |
| Privilege escalation | sudo `1.9.17` — CVE-2025-32463 → root |
