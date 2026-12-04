#!/usr/bin/env bash
# failed-logins.sh - summarize failed SSH logins (top IPs and usernames).
# Usage: sudo ./failed-logins.sh [hours=24]
set -uo pipefail
hours=${1:-24}
if command -v journalctl &>/dev/null; then
    data=$(journalctl -u ssh -u sshd --since "${hours} hours ago" --no-pager 2>/dev/null | grep -i 'failed password\|invalid user')
else
    data=$(grep -hi 'failed password\|invalid user' /var/log/auth.log /var/log/secure 2>/dev/null)
fi
[[ -z $data ]] && { echo "No failed logins found."; exit 0; }
echo "== Total failures: $(wc -l <<<"$data")"
echo "== Top source IPs =="
grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' <<<"$data" | sort | uniq -c | sort -nr | head
echo "== Top usernames tried =="
grep -oE '(invalid user|for) [^ ]+' <<<"$data" | awk '{print $NF}' | sort | uniq -c | sort -nr | head
