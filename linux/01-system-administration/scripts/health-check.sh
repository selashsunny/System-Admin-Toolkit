#!/usr/bin/env bash
# health-check.sh - warn when CPU, memory, disk or services cross thresholds.
# Usage: ./health-check.sh [service ...]
# Env:   CPU_MAX=80 MEM_MAX=85 DISK_MAX=90
# Exit:  0 = healthy, 1 = at least one warning
set -euo pipefail

CPU_MAX="${CPU_MAX:-80}"
MEM_MAX="${MEM_MAX:-85}"
DISK_MAX="${DISK_MAX:-90}"
warnings=0

warn() { echo "WARN: $*"; warnings=$((warnings + 1)); }
ok()   { echo "OK:   $*"; }

# CPU load (1 min) relative to core count, as a percentage
cores=$(nproc)
load=$(awk '{print $1}' /proc/loadavg)
cpu_pct=$(awk -v l="$load" -v c="$cores" 'BEGIN{printf "%d", (l/c)*100}')
(( cpu_pct >= CPU_MAX )) && warn "CPU load ${cpu_pct}% (limit ${CPU_MAX}%)" || ok "CPU load ${cpu_pct}%"

# Memory
mem_pct=$(free | awk '/^Mem:/ {printf "%d", ($3/$2)*100}')
(( mem_pct >= MEM_MAX )) && warn "Memory ${mem_pct}% (limit ${MEM_MAX}%)" || ok "Memory ${mem_pct}%"

# Disks
while read -r use mount; do
    use=${use%\%}
    (( use >= DISK_MAX )) && warn "Disk $mount at ${use}%" || ok "Disk $mount at ${use}%"
done < <(df -P -x tmpfs -x devtmpfs | awk 'NR>1 {print $5, $6}')

# Services passed as arguments
for svc in "$@"; do
    if systemctl is-active --quiet "$svc"; then ok "service $svc running"
    else warn "service $svc NOT running"; fi
done

exit $(( warnings > 0 ))
