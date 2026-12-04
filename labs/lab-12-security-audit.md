# Lab 12 - Security Audit & Hardening 🔴
**Time:** 90 min · **Needs:** Ubuntu VM (snapshot first!)

## Steps
1. **Baseline score:** `sudo apt install lynis && sudo lynis audit system` - note the hardening index.
2. Run [`security-audit.sh`](../linux/04-security/scripts/security-audit.sh) and list 5 findings.
3. **Fix:** firewall default deny; disable root SSH + passwords; enable `unattended-upgrades`; install `fail2ban`; apply [`99-hardening.conf`](../linux/04-security/scripts/99-hardening.conf).
4. **Audit trail:**
   ```bash
   sudo apt install auditd
   sudo auditctl -w /etc/passwd -p wa -k passwd_changes
   sudo useradd testuser ; sudo ausearch -k passwd_changes | tail
   ```
5. **Integrity:** `sudo apt install aide && sudo aideinit`; modify a file in `/etc`; `sudo aide --check`.
6. **Attack your own box** (from a second VM you own): `nmap -sV target`; confirm only expected ports; try 6 bad SSH logins and watch fail2ban ban you.
7. Re-run Lynis; compare scores.

## Verify
Hardening index improved; you can explain every change and its trade-off.

## Challenge
Map findings to CIS Benchmark controls; write an exceptions list for anything you chose not to fix.

> Only test systems you own or are authorized to test.
