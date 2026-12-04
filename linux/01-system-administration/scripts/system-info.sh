#!/usr/bin/env bash
# system-info.sh - print a concise summary of the machine.
# Usage: ./system-info.sh
# Tested on: Ubuntu 22.04/24.04, Debian 12, RHEL/Rocky 9
# Missing tools are skipped instead of aborting the report.
set -uo pipefail

line() { printf '%s\n' "------------------------------------------------------------"; }
have() { command -v "$1" >/dev/null 2>&1; }

line; echo "HOST"
if have hostnamectl; then hostnamectl 2>/dev/null || hostname; else hostname; fi

line; echo "UPTIME"
uptime -p 2>/dev/null || true; uptime

line; echo "CPU"
if have lscpu; then lscpu | grep -E 'Model name|^CPU\(s\)|Thread|Core'; else grep -m1 'model name' /proc/cpuinfo; nproc; fi

line; echo "MEMORY"
if have free; then free -h; else grep -E 'MemTotal|MemAvailable' /proc/meminfo; fi

line; echo "DISK"
df -hT -x tmpfs -x devtmpfs 2>/dev/null || df -h

line; echo "NETWORK"
if have ip; then ip -brief address; elif have hostname; then hostname -I 2>/dev/null || echo "(no ip tool)"; else echo "(no ip tool)"; fi

line; echo "LOGGED IN"
if have who; then who; else echo "(who not available)"; fi

line; echo "TOP 5 CPU"
ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu | head -6
line; echo "TOP 5 MEM"
ps -eo pid,user,%cpu,%mem,comm --sort=-%mem | head -6
line
