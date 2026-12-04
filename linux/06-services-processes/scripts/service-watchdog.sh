#!/usr/bin/env bash
# service-watchdog.sh - restart a systemd service if it is not active.
# Usage: sudo ./service-watchdog.sh nginx
# Cron:  */5 * * * * /usr/local/bin/service-watchdog.sh nginx
set -euo pipefail
svc=${1:?Usage: $0 <service>}
log=/var/log/service-watchdog.log

if systemctl is-active --quiet "$svc"; then exit 0; fi
echo "$(date '+%F %T') $svc is DOWN - restarting" >> "$log"
if systemctl restart "$svc"; then
    echo "$(date '+%F %T') $svc restarted OK" >> "$log"
else
    echo "$(date '+%F %T') $svc FAILED to restart" >> "$log"; exit 1
fi
