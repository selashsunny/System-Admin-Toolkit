# Disk Full

**Symptoms:** "No space left on device", services failing, can't write files.

```bash
df -h                       # which filesystem is full?
df -i                       # OR are inodes exhausted? (many tiny files)
sudo du -xh / --max-depth=1 2>/dev/null | sort -rh | head
sudo du -xh /var --max-depth=2 2>/dev/null | sort -rh | head
```

## Common culprits and fixes
| Culprit | Fix |
|---------|-----|
| Huge logs in `/var/log` | `sudo journalctl --vacuum-size=200M`; configure `logrotate` |
| Package cache | `sudo apt clean` / `sudo dnf clean all` |
| Old kernels | `sudo apt autoremove --purge` |
| Docker | `docker system prune` |
| Deleted file still held open | `sudo lsof +L1` → restart that process |
| Core dumps | `coredumpctl`, remove `/var/lib/systemd/coredump/*` |
| Inode exhaustion | find dir with most files: `for d in /var/*; do echo "$(find $d | wc -l) $d"; done \| sort -nr \| head` |

> **Gotcha:** `df` shows full but `du` doesn't add up → a deleted file is still open (`lsof +L1`) or a mount hides files beneath it.

**Prevent:** monitoring alert at 80%, logrotate, separate `/var`, LVM to grow online.
