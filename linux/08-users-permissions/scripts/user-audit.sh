#!/usr/bin/env bash
# user-audit.sh - READ-ONLY account review.
# Usage: sudo ./user-audit.sh
set -uo pipefail
h() { printf '\n=== %s ===\n' "$*"; }
h "Human users (UID >= 1000)"; awk -F: '$3>=1000 && $1!="nobody" {printf "%-15s uid=%-6s shell=%s\n",$1,$3,$7}' /etc/passwd
h "UID 0 accounts"; awk -F: '$3==0 {print $1}' /etc/passwd
h "Sudo/wheel/admin members"; getent group sudo wheel admin 2>/dev/null
h "sudoers.d entries"; ls -l /etc/sudoers.d 2>/dev/null
h "Password aging (human users)"
for u in $(awk -F: '$3>=1000 && $1!="nobody" {print $1}' /etc/passwd); do
    printf '%-15s ' "$u"; chage -l "$u" 2>/dev/null | awk -F': ' '/Password expires|Last password change/ {printf "%s | ", $2}'; echo
done
h "Last login per user"; lastlog 2>/dev/null | awk 'NR==1 || $0 !~ /Never logged in/'
h "Locked accounts"; passwd -Sa 2>/dev/null | awk '$2=="L"{print $1}'
