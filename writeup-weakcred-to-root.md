# CNIT471 Vulnerable VM — Writeup

**Attack path:** weak user-account password (SSH) → `sudo` CVE-2025-32463 (chroot) → root

---

## 1. Box overview

| Field | Value |
|-------|-------|
| Base OS | Debian 13 (Trixie) x86_64 |
| Difficulty | Easy |
| Flags | 1 (root) |
| Foothold | Weak password on a local user account (SSH) |
| Privilege escalation | `sudo` 1.9.17 — CVE-2025-32463 → root |

**Path at a glance:** enumerate the host → authenticate to SSH as a low-privilege user whose password is weak/guessable → confirm the host runs a vulnerable `sudo` → use CVE-2025-32463 to obtain a root shell → read the root flag.

> **Scope of this document.** This is the *analysis and report* — box-design rationale, the root cause of each weakness, the ATT&CK mapping, and remediation. The hands-on exploitation commands come from the public PoC and your lab materials and are not reproduced here.

---

## 2. Weakness 1 — Foothold: weak account credentials

**What it is.** A local user account is provisioned with a weak, guessable password while password-based SSH authentication is enabled and no rate-limiting or lockout is in place. An attacker who discovers the SSH service can authenticate as that user through credential guessing.

**Root cause — three compounding misconfigurations:**
- A low-entropy password (dictionary word, common password, or reused credential).
- Password authentication enabled on a network-reachable SSH service.
- No brute-force resistance (no account lockout, no `fail2ban`/rate-limiting, no MFA).

**Why it works as a teaching foothold.** This is the most common real-world initial-access vector and needs no software vulnerability at all — only poor credential hygiene — which makes it a clean, reliable, hardware-independent entry point for a VM-based lab.

---

## 3. Weakness 2 — Privilege escalation: sudo CVE-2025-32463

**What it is.** The host runs a `sudo` version in the vulnerable range. CVE-2025-32463 is a local privilege-escalation flaw in sudo's `--chroot` (`-R`) handling: `sudo` before `1.9.17p1` uses `/etc/nsswitch.conf` from a user-controlled directory when the `--chroot` option is set, letting a local user cause sudo to load an attacker-controlled shared library and execute code as root.

**Key facts.**

| Field | Value |
|-------|-------|
| CVE | CVE-2025-32463 |
| Affected | `sudo` 1.9.14 – 1.9.17 (fixed in `1.9.17p1`) |
| CWE | CWE-427 (Uncontrolled Search Path Element) |
| CVSS v3.1 | `9.3` Critical — `CVSS:3.1/AV:L/AC:L/PR:N/UI:N/S:C/C:H/I:H/A:H` (some vendors score it `7.8`) |
| Published | 2025-06-30 — later added to CISA's Known Exploited Vulnerabilities catalog |
| Precondition | **None in sudoers** — the default sudo config is vulnerable; the user needs no sudo rights |

**Root cause.** The flaw is in how sudo resolves paths for the chroot feature: it consults NSS configuration from inside the user-supplied root directory while still privileged, so a crafted `nsswitch.conf` referencing an attacker-provided library is loaded in a root context. Because no sudoers entry is required, any local shell — including the weak-credential user from stage 1 — qualifies.

**Why it pairs well with the foothold.** It needs only local code execution (which the SSH login provides) and no special privileges or hardware, so it reliably completes the chain on a VM.

---

## 4. MITRE ATT&CK mapping

| Tactic | Technique | ID | Where it appears |
|--------|-----------|-----|------------------|
| Credential Access | Brute Force: Password Guessing | T1110.001 | guessing the weak SSH password |
| Initial Access | Valid Accounts: Local Accounts | T1078.003 | authenticating with the guessed credential |
| Privilege Escalation | Exploitation for Privilege Escalation | T1068 | CVE-2025-32463 |
| Privilege Escalation | Abuse Elevation Control Mechanism: Sudo and Sudo Caching | T1548.003 | sudo as the abused mechanism |

---

## 5. Lessons & remediation

**Credential hygiene (fixes weakness 1):**
- Enforce strong, unique passwords; prohibit dictionary and reused credentials.
- Prefer SSH key-based authentication and disable password auth (`PasswordAuthentication no`).
- Add brute-force resistance: `fail2ban` or equivalent, account lockout, and MFA.
- Restrict SSH exposure to a management network, allowlist, or VPN.

**Patch management (fixes weakness 2):**
- Update `sudo` to `1.9.17p1` or later. CVE-2025-32463 was fixed upstream within days of disclosure and sits on CISA's KEV list, so it is a patch-now item.
- The sudo maintainers flagged the chroot feature itself as the problem surface; it is slated for deprecation.

**Principle lessons for students:**
- *Defense in depth.* A weak password alone yields only a limited user; it is the **combination** with an unpatched local privesc that reaches root. Closing either link breaks the chain.
- *Least privilege and current patching matter even for "local-only" bugs* — once an attacker has any foothold, a local privesc becomes full compromise.
- *Detection.* Monitor auth logs for repeated SSH failures (brute force) and watch for unusual `sudo -R` / chroot usage.

---

## 6. Notes on scope

This is the deliberately "thin" design: one root flag, a two-step chain. Two low-cost ways to add depth without changing the theme:
- Place a **user flag** readable right after the SSH foothold (before privesc) so the box has two flags.
- Document an **alternate privesc** path for bonus credit, giving more than one route to root.

---

## References

- NVD — CVE-2025-32463: https://nvd.nist.gov/vuln/detail/CVE-2025-32463
- sudo security advisory (chroot bug): https://www.sudo.ws/security/advisories/chroot_bug/
- CISA Known Exploited Vulnerabilities catalog: https://www.cisa.gov/known-exploited-vulnerabilities-catalog
