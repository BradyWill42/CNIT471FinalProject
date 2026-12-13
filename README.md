# CNIT471-PiSploit — Submission Package

A themed, intentionally vulnerable VM for the CNIT 47100 User-Generated
Vulnerable VM assignment. The box presents a **Raspberry Pi running RaspAP**
(Wi-Fi access-point software) that has been left exposed on the network.

| Field | Value |
|-------|-------|
| VM name | `CNIT471-PiSploit` |
| Internal hostname | `raspberrypi` |
| Base OS | Debian 13 (Trixie) x86_64 |
| Flags | 2 (user + root) |
| Foothold | RaspAP 3.3.2 — **CVE-2025-50428** (cmd injection, pub. 2025-08-27) |
| Privilege escalation | sudo 1.9.17 — **CVE-2025-32463** (chroot, pub. 2025-06-30) |

> Both CVEs fall inside the required 18-month window as of December 2026.

## Deliverables in this package

| File | Purpose | Rubric row |
|------|---------|-----------|
| `build.sh` | Automated build / provisioning script | Build script |
| `build-guide.md` | Detailed build guide (Markdown) | Detailed build guide |
| `walkthrough.md` | Full exploit-path walkthrough + lessons (Markdown) | Walkthrough |
| `exploit-summary.md` | Brief exploit-path summary (Markdown) | Brief summary |
| `mitre-attack-mapping.md` | MITRE ATT&CK alignment | MITRE map alignment |
| `local.txt` | User flag (place at `/var/www/local.txt`, `0644`, `www-data`) | Flags + permissions |
| `proof.txt` | Root flag (place at `/root/proof.txt`, `0700`, `root`) | Flags + permissions |
| `screenshots-checklist.md` | Required-screenshots doc (you capture + fill IP/VM name) | Additional requirements |

## Rubric coverage

- **Minimum specs** — 2 vCPU / 2048 MB / 20 GB / `open-vm-tools` (see build-guide.md §2, §5).
- **Walkthrough** — logins, programs, credentials, full attack path, lessons (walkthrough.md).
- **Flags with permissions** — `local.txt` `0644`, `proof.txt` `0700` (build.sh §3, build-guide.md §8).
- **MITRE map** — mitre-attack-mapping.md, cross-referenced in the walkthrough.
- **CVE within 18 months** — CVE-2025-50428 and CVE-2025-32463 (both 2025).
- **Minimum deliverables** — build script, build guide, walkthrough, brief summary, MITRE map, flags in `.txt` — all present.

## Public exploit references (download onto the attacker host; not bundled)

- CVE-2025-50428 (RaspAP) — PoC: `github.com/security-smarttecs/cve-2025-50428`
- CVE-2025-32463 (sudo)   — Exploit-DB `EDB-52352`; PoC: `github.com/morgenm/sudo-chroot-CVE-2025-32463`
