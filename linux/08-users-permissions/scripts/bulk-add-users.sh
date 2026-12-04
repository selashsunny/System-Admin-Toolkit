#!/usr/bin/env bash
# bulk-add-users.sh - create users from a CSV: username,fullname,group
# Usage: sudo ./bulk-add-users.sh users.csv
# Each user gets a random temporary password and must change it at first login.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Run as root."; exit 1; }
csv=${1:?Usage: $0 users.csv}

while IFS=, read -r user full grp; do
    [[ -z $user || $user == \#* ]] && continue
    if id "$user" &>/dev/null; then echo "skip: $user exists"; continue; fi
    getent group "$grp" &>/dev/null || groupadd "$grp"
    useradd -m -s /bin/bash -c "$full" -G "$grp" "$user"
    pw=$(openssl rand -base64 12)
    echo "$user:$pw" | chpasswd
    chage -d 0 "$user"
    echo "created: $user  temp-password: $pw"
done < "$csv"
