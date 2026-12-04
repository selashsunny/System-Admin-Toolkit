# ⚙️ System Services & Processes

## Level: Beginner → Advanced

### systemd essentials
```bash
systemctl status nginx
sudo systemctl start|stop|restart|reload nginx
sudo systemctl enable --now nginx      # start at boot + now
sudo systemctl disable nginx
sudo systemctl mask nginx              # prevent any start
systemctl list-units --type=service --state=running
systemctl list-unit-files --state=enabled
systemctl --failed
sudo systemctl daemon-reload           # after editing unit files
journalctl -u nginx -f                 # follow logs for a service
```

### Create your own service
Unit file: [`scripts/myapp.service`](scripts/myapp.service)
```bash
sudo cp scripts/myapp.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now myapp
```
Override without editing vendor files: `sudo systemctl edit nginx` (creates a drop-in).

### Targets (runlevels)
| Target | Old runlevel | Meaning |
|--------|--------------|---------|
| `poweroff.target` | 0 | Shutdown |
| `rescue.target` | 1 | Single user |
| `multi-user.target` | 3 | Text multi-user |
| `graphical.target` | 5 | GUI |
| `reboot.target` | 6 | Reboot |

### Processes
```bash
ps aux                           # all processes
ps -ef --forest                  # tree view
top / htop                       # live view
pgrep -a nginx
pidof sshd
kill PID            # SIGTERM (polite)
kill -9 PID         # SIGKILL (last resort)
killall name ; pkill -f pattern
nice -n 10 cmd ; renice -n 5 -p PID
```
| Signal | # | Use |
|--------|---|-----|
| SIGHUP | 1 | Reload config |
| SIGINT | 2 | Ctrl+C |
| SIGTERM | 15 | Graceful stop |
| SIGKILL | 9 | Force kill |
| SIGSTOP/CONT | 19/18 | Pause/resume |

### Jobs
```bash
long_cmd &        # background
jobs ; fg %1 ; bg %1
nohup cmd &       # survive logout
tmux / screen     # persistent sessions
```

### Resource limits & cgroups
```bash
ulimit -a
systemd-cgtop
sudo systemctl set-property myapp.service MemoryMax=500M CPUQuota=50%
```

### Find what's using something
```bash
sudo lsof -p PID           # open files of a process
sudo lsof +D /mnt/data     # who is using a directory
sudo fuser -vm /mnt/data
sudo strace -p PID         # system calls (debugging)
```

### Scripts
- [`scripts/service-watchdog.sh`](scripts/service-watchdog.sh) - restart a service if down, with logging
- [`scripts/top-processes.sh`](scripts/top-processes.sh) - top CPU/memory consumers
- [`scripts/myapp.service`](scripts/myapp.service) - example unit file
