#!/usr/bin/env bash
# send-alert.sh - send a message by email (mail) and/or webhook (Slack/Discord/Teams compatible JSON).
# Usage: ALERT_EMAIL=admin@example.com ALERT_WEBHOOK=https://... ./send-alert.sh "Disk 95% on $(hostname)"
set -uo pipefail
msg=${1:?Usage: $0 "message"}
host=$(hostname)
if [[ -n ${ALERT_EMAIL:-} ]] && command -v mail &>/dev/null; then
    echo "$msg" | mail -s "[ALERT] $host" "$ALERT_EMAIL"
fi
if [[ -n ${ALERT_WEBHOOK:-} ]]; then
    payload=$(printf '{"text":"[%s] %s"}' "$host" "${msg//\"/\\\"}")
    curl -fsS -m 10 -H 'Content-Type: application/json' -d "$payload" "$ALERT_WEBHOOK" >/dev/null || echo "webhook failed"
fi
logger -t send-alert "$msg"
