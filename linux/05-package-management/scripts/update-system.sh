#!/usr/bin/env bash
# update-system.sh - update packages on apt, dnf, yum, pacman or zypper systems.
# Usage: sudo ./update-system.sh [--reboot-if-needed]
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Run as root (sudo)."; exit 1; }

if   command -v apt    &>/dev/null; then apt update && apt -y upgrade && apt -y autoremove
elif command -v dnf    &>/dev/null; then dnf -y upgrade && dnf -y autoremove
elif command -v yum    &>/dev/null; then yum -y update
elif command -v pacman &>/dev/null; then pacman -Syu --noconfirm
elif command -v zypper &>/dev/null; then zypper --non-interactive update
else echo "No supported package manager found."; exit 1; fi

if [[ ${1:-} == "--reboot-if-needed" ]]; then
    if [[ -f /var/run/reboot-required ]] || { command -v needs-restarting &>/dev/null && ! needs-restarting -r &>/dev/null; }; then
        echo "Reboot required - rebooting in 1 minute."; shutdown -r +1
    else echo "No reboot needed."; fi
fi
