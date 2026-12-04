# 📊 Logging & Monitoring

## Level: Intermediate → Pro

### Where logs live
| Path | Content |
|------|---------|
| `/var/log/syslog` or `/var/log/messages` | General system log |
| `/var/log/auth.log` or `/var/log/secure` | Authentication, sudo, SSH |
| `/var/log/kern.log`, `dmesg` | Kernel |
| `/var/log/nginx/`, `/var/log/apache2/` | Web servers |
| `journalctl` | systemd journal (binary) |

### journalctl
```bash
journalctl -f                          # follow
journalctl -u nginx --since "2 hours ago"
journalctl -p err -b                   # errors since boot
journalctl --disk-usage
sudo journalctl --vacuum-time=14d
journalctl _UID=1000 -o verbose
```

### logrotate
Example: [`scripts/logrotate-myapp.conf`](scripts/logrotate-myapp.conf) → `/etc/logrotate.d/myapp`
```bash
sudo logrotate -d /etc/logrotate.d/myapp    # debug dry run
sudo logrotate -f /etc/logrotate.d/myapp    # force
```

### Quick log analysis
```bash
grep -i "failed password" /var/log/auth.log | awk '{print $(NF-3)}' | sort | uniq -c | sort -nr | head
awk '{print $9}' access.log | sort | uniq -c
zgrep "error" /var/log/syslog*.gz
```

### Performance tools
```bash
htop ; vmstat 1 ; iostat -xz 1 ; sar -u 1 5 ; free -h
nethogs ; iftop ; nload                  # bandwidth
dstat -cdngy
```
Install `sysstat` and enable it to keep historical data (`sar -r -f /var/log/sysstat/saXX`).

### Monitoring stacks
| Tool | Purpose |
|------|---------|
| Prometheus + node_exporter + Grafana | Metrics & dashboards |
| Alertmanager | Alert routing |
| Loki / ELK / Graylog | Centralized logs |
| Zabbix / Nagios / Icinga / Netdata | All-in-one monitoring |
| Uptime Kuma | Simple uptime checks |

### Remote logging with rsyslog
```
# client: /etc/rsyslog.d/90-remote.conf
*.* @@logserver.example.com:514
```

### Scripts
- [`scripts/log-watch.sh`](scripts/log-watch.sh) - alert on patterns in a log file
- [`scripts/failed-logins.sh`](scripts/failed-logins.sh) - summarize SSH failures
- [`scripts/logrotate-myapp.conf`](scripts/logrotate-myapp.conf)
