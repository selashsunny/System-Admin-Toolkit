# Lab 11 - Break & Fix Troubleshooting 🔴
**Time:** 90 min · Work with a partner: one breaks, one fixes (or break, wait, fix tomorrow). Use a disposable VM.

| # | Break it | Symptom | Hint |
|---|----------|---------|------|
| 1 | `sudo chmod 000 /etc/nginx/nginx.conf` | nginx won't start | permissions → `journalctl -u nginx` |
| 2 | Fill disk: `fallocate -l 90%` of free space into `/tmp/big` | writes fail | `df`, `du`, `lsof +L1` |
| 3 | Typo in `/etc/fstab` (use `nofail`-less bogus UUID) | boot to emergency shell | `mount -a` before reboot! |
| 4 | `echo "nameserver 203.0.113.9" \| sudo tee /etc/resolv.conf` (if not a symlink) | names don't resolve, IPs do | `dig`, `resolvectl` |
| 5 | `sudo systemctl mask ssh` | can't SSH | console access, `unmask` |
| 6 | Run `while :; do :; done &` x cores | high load | `top`, `kill` |
| 7 | `sudo chown -R root:root ~/.ssh && chmod 777 ~/.ssh` | key login rejected | `/var/log/auth.log` |
| 8 | Stop a DB service that the app depends on | app returns 502 | `systemctl list-dependencies` |
| 9 | Change default route: `sudo ip route del default` | no internet | `ip route`, `ip route add default via ...` |
| 10 | Create 1M tiny files in a tiny filesystem | "No space" but `df -h` shows free | `df -i` |

### Windows set
1. Disable `Dnscache`/set wrong DNS - names fail.
2. Stop `wuauserv` and rename `SoftwareDistribution` - updates fail.
3. Block 445 with firewall - shares inaccessible.
4. Set a service's startup to Disabled - app dependency fails.

## Rules
Write for each: **symptom → evidence → root cause → fix → prevention** (use the template in [`docs/incident-report-template.md`](../docs/incident-report-template.md)).
