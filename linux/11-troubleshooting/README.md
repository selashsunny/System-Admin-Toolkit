# 🔧 Linux Troubleshooting

## Method (works for everything)
1. **Define** the symptom precisely - what, since when, what changed?
2. **Reproduce** and gather evidence (logs, metrics) before changing anything.
3. **Hypothesize** from most likely/cheapest to test.
4. **Change one thing at a time**; record it.
5. **Verify**, then document the fix.

## Where to look first
```bash
journalctl -xe                       # recent errors
journalctl -p err -b                 # errors this boot
journalctl -u SERVICE --since "1 hour ago"
dmesg -T | tail -50                  # kernel/hardware
tail -f /var/log/syslog              # Debian  (/var/log/messages on RHEL)
systemctl --failed
```

## Guides
| Problem | Guide |
|---------|-------|
| Disk full / out of inodes | [disk-full.md](disk-full.md) |
| High CPU / load | [high-cpu-load.md](high-cpu-load.md) |
| Out of memory / OOM killer | [out-of-memory.md](out-of-memory.md) |
| Network / DNS problems | [network-dns.md](network-dns.md) |
| Cannot SSH in | [cannot-ssh.md](cannot-ssh.md) |
| Service will not start | [service-wont-start.md](service-wont-start.md) |
| Boot failure / recovery | [boot-recovery.md](boot-recovery.md) |
| Slow system / disk I/O | [slow-io.md](slow-io.md) |

## Script
- [`scripts/collect-diagnostics.sh`](scripts/collect-diagnostics.sh) - bundles logs and system state into one archive for analysis or a support ticket.
