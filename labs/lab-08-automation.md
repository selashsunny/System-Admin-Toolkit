# Lab 08 - Automation: Backup + Alert 🟡
**Time:** 60 min

## Goal
Run a nightly backup via a **systemd timer**, alert if it fails.

## Steps
1. Install the scripts:
   ```bash
   sudo install -m 755 linux/12-automation/scripts/backup-with-rotation.sh /usr/local/bin/
   sudo install -m 755 linux/12-automation/scripts/send-alert.sh /usr/local/bin/
   ```
2. Copy `backup.service` / `backup.timer` to `/etc/systemd/system/`, adjust paths.
3. Add failure notification - in `backup.service` under `[Unit]`: `OnFailure=backup-alert.service`; create `backup-alert.service`:
   ```ini
   [Service]
   Type=oneshot
   Environment=ALERT_WEBHOOK=https://example.invalid/hook
   ExecStart=/usr/local/bin/send-alert.sh "backup FAILED on %H"
   ```
4. `sudo systemctl daemon-reload && sudo systemctl enable --now backup.timer`
5. Test: `sudo systemctl start backup.service`, `journalctl -u backup.service`, `systemctl list-timers`.
6. Break it on purpose (bad source path) → confirm alert fires.

## Verify
Archive exists, old ones rotate, failure triggers the alert unit.

## Challenge
Do the same with cron + `flock`, then compare logging and missed-run behaviour (`Persistent=true`).
