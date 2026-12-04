# Slow System / Disk I/O

```bash
iostat -xz 1 5           # %util near 100 and high await = saturated disk
iotop -oPa               # who is doing I/O (root)
vmstat 1 5               # 'wa' column
sudo smartctl -H /dev/sda
dmesg -T | grep -i -E 'ata|i/o error|reset'
```

## Causes
- Backup/antivirus/indexer running → reschedule, `ionice -c3 cmd`
- Swapping due to low RAM → see [out-of-memory.md](out-of-memory.md)
- Failing disk (reallocated sectors in SMART, I/O errors in dmesg) → replace
- Wrong scheduler / mount options → `noatime`, tune per SSD/HDD
- Degraded RAID → `cat /proc/mdstat`
- Network filesystem latency (NFS) → `nfsstat`, check network

**Benchmark safely:** `fio --name=test --size=1G --rw=randrw --bs=4k --iodepth=16 --runtime=30 --time_based`
