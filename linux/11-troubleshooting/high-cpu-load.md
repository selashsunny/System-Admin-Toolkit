# High CPU / Load

```bash
uptime                       # load avg vs core count (nproc)
top -o %CPU     # or htop
ps -eo pid,user,%cpu,%mem,etime,cmd --sort=-%cpu | head
vmstat 1 5                   # r=run queue, wa=iowait, si/so=swap
mpstat -P ALL 1 3            # per-core (sysstat)
pidstat 1 5
```

## Interpret
- **High `us`** (user): application busy → profile it (`perf top`, `strace -c -p PID`).
- **High `sy`** (system): kernel work, many syscalls, network interrupts.
- **High `wa`** (iowait): storage is the bottleneck → see [slow-io.md](slow-io.md).
- **High load, low CPU:** processes stuck in D state (I/O) → `ps aux | awk '$8 ~ /D/'`.
- **High `st`:** noisy neighbour on a VM.

## Actions
1. Identify the process; check if it's expected (backup, indexing, cron).
2. `renice +10 -p PID` or `cpulimit` to throttle.
3. Check runaway loops, malware (unknown binaries, crypto miners in `/tmp`).
4. Restart the service gracefully; look for a memory leak or bad deploy.
