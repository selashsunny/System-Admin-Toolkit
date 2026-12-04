#!/usr/bin/env bash
# collect-diagnostics.sh - gather system state and logs into a tar.gz for troubleshooting.
# Usage: sudo ./collect-diagnostics.sh
# NOTE: review the archive for sensitive data before sharing it.
set -uo pipefail
out=/tmp/diag-$(hostname)-$(date +%Y%m%d-%H%M%S)
mkdir -p "$out"

run() { local name=$1; shift; "$@" > "$out/$name.txt" 2>&1; }
run os        cat /etc/os-release
run uname     uname -a
run uptime    uptime
run cpu       lscpu
run memory    free -h
run disk      df -hT
run inodes    df -i
run blk       lsblk -f
run mounts    findmnt
run net-addr  ip a
run net-route ip route
run listening ss -tulpn
run processes ps auxf
run services  systemctl list-units --type=service --no-pager
run failed    systemctl --failed --no-pager
run dmesg     dmesg -T
run journal   journalctl -p warning -b --no-pager -n 2000
run packages-recent bash -c 'ls -lt /var/log/apt/ /var/log/dnf* 2>/dev/null | head'
run last-logins last -n 30

tar -czf "$out.tar.gz" -C "$(dirname "$out")" "$(basename "$out")" && rm -rf "$out"
echo "Diagnostics saved to $out.tar.gz"
