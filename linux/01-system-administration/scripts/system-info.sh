#!/usr/bin/env bash
# system-info.sh - print a concise summary of the machine.
# Usage: ./system-info.sh
# Tested on: Ubuntu 22.04/24.04, Debian 12, RHEL/Rocky 9
set -euo pipefail

line() { printf '%s\n' "------------------------------------------------------------"; }

line; echo "HOST";      hostnamectl 2>/dev/null || hostname
line; echo "UPTIME";    uptime -p; uptime
line; echo "CPU";       lscpu | grep -E 'Model name|^CPU\(s\)|Thread|Core'
line; echo "MEMORY";    free -h
line; echo "DISK";      df -hT -x tmpfs -x devtmpfs
line; echo "NETWORK";   ip -brief address
line; echo "LOGGED IN"; who
line; echo "TOP 5 CPU"; ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu | head -6
line; echo "TOP 5 MEM"; ps -eo pid,user,%cpu,%mem,comm --sort=-%mem | head -6
line
