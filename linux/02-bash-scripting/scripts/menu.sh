#!/usr/bin/env bash
# menu.sh - simple interactive admin menu using `select`.
set -uo pipefail
PS3="Choose an option: "
options=("Disk usage" "Memory" "Uptime" "Logged-in users" "Quit")
select opt in "${options[@]}"; do
    case $opt in
        "Disk usage")      df -h ;;
        "Memory")          free -h ;;
        "Uptime")          uptime ;;
        "Logged-in users") who ;;
        "Quit")            break ;;
        *)                 echo "Invalid choice" ;;
    esac
done
