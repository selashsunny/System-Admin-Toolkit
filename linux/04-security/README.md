# 🔐 Linux Security & Hardening

## Level: Intermediate → Pro

### Security basics checklist
- [ ] Patch regularly (`unattended-upgrades` / `dnf-automatic`)
- [ ] Disable root SSH login, use keys, consider changing nothing else blindly
- [ ] Enable a firewall (default deny incoming)
- [ ] Least-privilege users; use `sudo`, not shared root
- [ ] Remove unused packages/services
- [ ] Centralize and review logs
- [ ] Back up and *test restores*
- [ ] Enable MAC (SELinux on RHEL, AppArmor on Ubuntu)

### Firewall baseline (UFW)
```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow OpenSSH
sudo ufw enable
```

### Fail2ban (block brute force)
```bash
sudo apt install fail2ban
sudo tee /etc/fail2ban/jail.local <<'CFG'
[sshd]
enabled = true
maxretry = 5
findtime = 10m
bantime = 1h
CFG
sudo systemctl enable --now fail2ban
sudo fail2ban-client status sshd
```

### SELinux / AppArmor
```bash
getenforce; sudo setenforce 0|1       # SELinux
sudo ausearch -m avc -ts recent       # SELinux denials
sudo aa-status                        # AppArmor
```

### Find risky things
```bash
sudo find / -perm -4000 -type f 2>/dev/null     # SUID binaries
sudo find / -xdev -type f -perm -0002 2>/dev/null # world-writable files
sudo awk -F: '($2=="") {print $1}' /etc/shadow  # empty passwords
ss -tulpn                                       # unexpected listeners
last -a | head; lastb | head                    # logins / failed logins
```

### Auditing & integrity
```bash
sudo apt install auditd aide lynis
sudo lynis audit system            # hardening score + suggestions
sudo aideinit                      # file integrity baseline
sudo auditctl -w /etc/passwd -p wa -k passwd_changes
```

### Encryption
```bash
gpg --full-generate-key
gpg -c secret.txt                        # symmetric encrypt
sudo cryptsetup luksFormat /dev/sdb1     # disk encryption (DESTROYS data)
openssl req -x509 -newkey rsa:4096 -nodes -keyout key.pem -out cert.pem -days 365
```

### Kernel hardening (sysctl)
See [`scripts/99-hardening.conf`](scripts/99-hardening.conf).

### Scripts
- [`scripts/security-audit.sh`](scripts/security-audit.sh) - read-only quick audit
- [`scripts/99-hardening.conf`](scripts/99-hardening.conf) - sysctl hardening example

### References
CIS Benchmarks, Lynis, Ubuntu Security Guide, Red Hat Hardening Guides.
