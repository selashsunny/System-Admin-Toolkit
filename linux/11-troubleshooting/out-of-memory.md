# Out of Memory / OOM Killer

```bash
free -h
vmstat 1 5                               # si/so > 0 means swapping
ps -eo pid,user,%mem,rss,cmd --sort=-%mem | head
sudo dmesg -T | grep -i -E 'out of memory|oom|killed process'
sudo journalctl -k | grep -i oom
cat /proc/meminfo | head -20
```

**"Available" matters, not "free"** - Linux uses spare RAM for cache.

## Fixes
- Restart/limit the leaking service: `systemctl set-property app.service MemoryMax=1G`
- Add swap (see [storage](../07-storage-filesystems/README.md#swap)) as a safety net, not a cure
- Tune the app (JVM `-Xmx`, DB buffers)
- Protect critical process: `echo -1000 | sudo tee /proc/PID/oom_score_adj`
- Add RAM or scale out

**Tip:** In containers, OOM happens at the cgroup limit: `docker inspect -f '{{.State.OOMKilled}}' name`.
