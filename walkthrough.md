# CNIT471-PiSploit — Walkthrough

**Box:** `CNIT471-PiSploit` · **Hostname:** `raspberrypi` · **Flags:** 2 (user + root)

Goal: gain an interactive shell on an exposed Raspberry Pi running RaspAP, read
the user flag, then escalate to root and read the root flag.

> Exploit code is **not reproduced** here. Each step cites the canonical public
> exploit; download it onto your attacker host and run it against the target.
> Replace the `[screenshot: ...]` markers with your own captures.

Set a convenience variable:

```
export TARGET=<box-ip>      # e.g. 10.x.x.x on the lab subnet
```

---

## 1. Enumeration

Scan the host:

```
nmap -sC -sV -p- $TARGET
```

Expected: **22/tcp (OpenSSH)** and **80/tcp (lighttpd)**.

[screenshot: nmap results]

Fingerprint the web service and browse to it:

```
whatweb http://$TARGET/
curl -s -I http://$TARGET/
```

The web root redirects to the **RaspAP** management interface (`/login` or the
dashboard). RaspAP is wireless-router software commonly run on Raspberry Pi
devices — note the product and version in the page/footer.

[screenshot: RaspAP login page]

**Credential discovery.** RaspAP ships with a default web login of
`admin` / `secret`. This instance never changed it:

```
# browse to http://$TARGET/  and sign in with admin:secret
```

[screenshot: authenticated RaspAP dashboard]

---

## 2. Foothold — CVE-2025-50428 (RaspAP command injection)

**Vulnerability.** RaspAP `raspap-webgui` ≤ 3.3.2 improperly sanitizes the
`interface` parameter handled by `includes/hostapd.php`, allowing OS command
injection that runs as the web-server user (`www-data`). CVSS 9.8.

**Public exploit (download to attacker host):**
- PoC: `https://github.com/security-smarttecs/cve-2025-50428`
- (Metasploit also carries a RaspAP command-injection module,
  `exploit/unix/http/raspap/rce`, for the older 2.x chain.)

**Procedure.** With a valid session (`admin:secret`), run the published PoC
against the target's hostapd settings endpoint to execute a command as
`www-data`, then upgrade to an interactive shell (e.g. catch a reverse shell
with `nc -lvnp <port>` on the attacker host, or spawn a TTY with Python/`script`
once you have execution). Follow the PoC's README for exact invocation.

[screenshot: command execution / shell as www-data]

Confirm your context:

```
id        # uid=33(www-data) gid=33(www-data)
hostname  # raspberrypi
```

[screenshot: id + hostname]

---

## 3. User flag — `local.txt`

From the `www-data` shell:

```
cat /var/www/local.txt
```

[screenshot: local.txt contents]

---

## 4. Privilege escalation — CVE-2025-32463 (sudo chroot)

**Enumerate.** Check the sudo version:

```
sudo --version | head -1      # Sudo version 1.9.17
```

Versions **1.9.14–1.9.17** are vulnerable to the `--chroot` (`-R`)
library-loading flaw (fixed in 1.9.17p1). Crucially, the attacker does **not**
need any entry in `sudoers`, so `www-data` qualifies.

**Public exploit (download to attacker host):**
- Exploit-DB `EDB-52352`
- PoC: `https://github.com/morgenm/sudo-chroot-CVE-2025-32463`

**Procedure.** Stage the published PoC on the target (as `www-data`) and run it;
it uses the `-R` chroot path to load an attacker-controlled NSS library while
sudoers is evaluated, returning a root shell. Follow the PoC's README.

[screenshot: root shell — id shows uid=0]

**Alternate route (bonus).** RaspAP installs a `sudoers` drop-in that grants
`www-data` passwordless `sudo` for networking commands. Inspect it:

```
sudo -ln                 # (via the foothold) list allowed commands
cat /etc/sudoers.d/*raspap* 2>/dev/null
```

Abusing an over-permissive entry is a second, independent path to root
(cf. CVE-2026-101860). Either route is accepted.

---

## 5. Root flag — `proof.txt`

From the root shell:

```
cat /root/proof.txt
```

[screenshot: proof.txt contents]

---

## 6. Lessons

This box is designed to teach:

1. **Patch management on current CVEs.** Both the foothold (CVE-2025-50428) and
   the root (CVE-2025-32463) were fixed upstream within days of disclosure.
   Running RaspAP ≤ 3.3.2 or sudo 1.9.14–1.9.17 is an avoidable exposure.
2. **Default credentials.** Shipping `admin:secret` turns an authenticated bug
   into a trivial one. Always change vendor defaults.
3. **Don't expose management UIs to the network.** RaspAP's own guidance is to
   keep the interface off untrusted networks; here it is the entire foothold.
4. **Least privilege for service accounts.** A web user that can reach a
   vulnerable `sudo` — or that is handed broad `sudo` rights via a drop-in — is a
   straight line from RCE to root. Scope `sudoers` tightly and keep `sudo`
   patched.
5. **Methodical enumeration pays.** Fingerprinting the app and matching its
   version to a recent advisory is the whole game.

---

## Appendix A — Credentials & flags

| Item | Value | Location | Perms |
|------|-------|----------|-------|
| RaspAP web login | `admin` / `secret` | `http://<ip>/` | — |
| User flag | `f31b26c24f7f352fc1939b45de90fcc6` | `/var/www/local.txt` | `0644` `www-data:www-data` |
| Root flag | `d2a736581a437fe66b39fd7755558b6c` | `/root/proof.txt` | `0700` `root:root` |

## Appendix B — References

- CVE-2025-50428 — RaspAP `raspap-webgui` command injection (NVD).
- CVE-2025-32463 — sudo `--chroot` local privilege escalation (NVD); Exploit-DB EDB-52352.
- RaspAP security guidance — keep the management UI off untrusted networks.
- MITRE ATT&CK alignment — see `mitre-attack-mapping.md`.
