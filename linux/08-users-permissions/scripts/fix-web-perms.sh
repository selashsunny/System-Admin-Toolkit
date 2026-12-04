#!/usr/bin/env bash
# fix-web-perms.sh - directories 755, files 644, owned by deploy user, group = web server.
# Usage: sudo ./fix-web-perms.sh /var/www/site deploy www-data
set -euo pipefail
root=${1:?Usage: $0 <webroot> <owner> <group>}; owner=${2:?}; group=${3:?}
chown -R "$owner:$group" "$root"
find "$root" -type d -exec chmod 755 {} +
find "$root" -type f -exec chmod 644 {} +
echo "Permissions fixed under $root"
