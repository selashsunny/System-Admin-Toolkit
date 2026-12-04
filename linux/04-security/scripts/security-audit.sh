#!/usr/bin/env bash
# security-audit.sh - READ-ONLY quick security review. Run with sudo for best results.
# Usage: sudo ./security-audit.sh
set -uo pipefail
h() { printf '\n=== %s ===\n' "$*"; }

h "Pending security updates"
if command -v apt &>/dev/null; then apt list --upgradable 2>/dev/null | tail -n +2 | head -20
elif command -v dnf &>/dev/null; then dnf -q check-update --security 2>/dev/null | head -20; fi

h "Listening services"; ss -tulpn 2>/dev/null

h "SSH settings"
sshd -T 2>/dev/null | grep -Ei '^(permitrootlogin|passwordauthentication|pubkeyauthentication|x11forwarding|maxauthtries)' \
  || grep -Ei '^\s*(PermitRootLogin|PasswordAuthentication)' /etc/ssh/sshd_config 2>/dev/null

h "Users with UID 0"; awk -F: '$3==0 {print $1}' /etc/passwd
h "Accounts with empty password"; awk -F: '($2=="" ) {print $1}' /etc/shadow 2>/dev/null || echo "(need root)"
h "Users with login shells"; grep -vE '(nologin|false)$' /etc/passwd | cut -d: -f1,6,7
h "Sudo group members"; getent group sudo wheel 2>/dev/null
h "SUID files (first 25)"; find / -xdev -perm -4000 -type f 2>/dev/null | head -25
h "World-writable files outside /tmp (first 20)"
find / -xdev -type f -perm -0002 -not -path '/tmp/*' -not -path '/var/tmp/*' 2>/dev/null | head -20
h "Firewall"
if command -v ufw &>/dev/null; then ufw status
elif command -v firewall-cmd &>/dev/null; then firewall-cmd --list-all
else nft list ruleset 2>/dev/null | head -30; fi
h "Recent failed logins"; (lastb 2>/dev/null | head -10) || journalctl -u ssh -u sshd --since "24 hours ago" 2>/dev/null | grep -i fail | tail -10
h "MAC status"; (getenforce 2>/dev/null || aa-status --enabled 2>/dev/null && echo "AppArmor enabled") || echo "none detected"
