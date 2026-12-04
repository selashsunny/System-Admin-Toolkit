# 🤖 Automation

## Level: Intermediate → Pro

### Cron
```bash
crontab -e ; crontab -l
# ┌ min ┌ hour ┌ day ┌ month ┌ weekday
  30 2 * * * /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1
  */5 * * * * /usr/local/bin/check.sh
  0 9 * * 1-5 /usr/local/bin/report.sh
```
Tips: use absolute paths, set `PATH`, redirect output, use `flock -n /tmp/job.lock cmd` to avoid overlap.
Sample: [`scripts/crontab.example`](scripts/crontab.example)

### systemd timers (modern cron)
Files: [`scripts/backup.service`](scripts/backup.service) + [`scripts/backup.timer`](scripts/backup.timer)
```bash
sudo cp scripts/backup.* /etc/systemd/system/
sudo systemctl daemon-reload && sudo systemctl enable --now backup.timer
systemctl list-timers
```
Benefits: logs in journald, `Persistent=true` catches missed runs, dependencies.

### One-off scheduling
```bash
echo "/path/job.sh" | at 23:00
atq
```

### Inotify (react to file changes)
```bash
inotifywait -m -e create,modify /watch/dir | while read -r d e f; do echo "$e $f"; done
```

### Configuration management with Ansible
Agentless, uses SSH.
```bash
sudo apt install ansible
ansible all -i inventory.ini -m ping
ansible-playbook -i inventory.ini scripts/playbook-webserver.yml --check   # dry run
ansible-playbook -i inventory.ini scripts/playbook-webserver.yml
```
Files: [`scripts/inventory.ini`](scripts/inventory.ini), [`scripts/playbook-webserver.yml`](scripts/playbook-webserver.yml)

### Other tools to explore
Terraform (infrastructure), cloud-init (first-boot setup), Puppet/Chef/Salt, GitHub Actions / GitLab CI for pipelines, Makefiles for task running.

### Automation principles
1. **Idempotent** - running twice is safe.
2. **Logged** - know what happened.
3. **Alerting** - failures must be noticed.
4. **Tested** - in a lab first.
5. **Version controlled** - all scripts in Git.

### Scripts
- [`scripts/backup-with-rotation.sh`](scripts/backup-with-rotation.sh) - tar backup with retention
- [`scripts/send-alert.sh`](scripts/send-alert.sh) - notify via email/webhook
- [`scripts/new-server-setup.sh`](scripts/new-server-setup.sh) - baseline for a fresh Ubuntu/Debian server
