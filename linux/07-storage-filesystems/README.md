# 💾 Storage & Filesystems

## Level: Intermediate → Pro

### Inspect
```bash
lsblk -f                  # devices + filesystems + UUIDs
blkid
df -hT ; df -i            # space and inodes
du -sh /var/* | sort -h   # what is big
findmnt
sudo fdisk -l
```

### Add a new disk (example /dev/sdb) ⚠️ destroys data on /dev/sdb
```bash
sudo parted /dev/sdb --script mklabel gpt mkpart primary ext4 0% 100%
sudo mkfs.ext4 /dev/sdb1          # or: mkfs.xfs
sudo mkdir /data
sudo mount /dev/sdb1 /data
# persist: use UUID
echo "UUID=$(sudo blkid -s UUID -o value /dev/sdb1) /data ext4 defaults,nofail 0 2" | sudo tee -a /etc/fstab
sudo mount -a                     # test fstab BEFORE rebooting
```

### Filesystem choice
| FS | Good for | Notes |
|----|----------|-------|
| ext4 | General purpose | Stable, shrink + grow |
| XFS | Large files, RHEL default | Grow only |
| Btrfs | Snapshots, compression | Advanced features |
| ZFS | Data integrity, pools | Out-of-tree on Linux |
| tmpfs | RAM disk | Lost on reboot |

### LVM (flexible volumes)
```bash
sudo pvcreate /dev/sdb /dev/sdc
sudo vgcreate vg_data /dev/sdb /dev/sdc
sudo lvcreate -n lv_app -L 20G vg_data
sudo mkfs.ext4 /dev/vg_data/lv_app
# grow online
sudo lvextend -r -L +5G /dev/vg_data/lv_app     # -r resizes filesystem too
sudo pvs ; sudo vgs ; sudo lvs
```
Snapshot: `sudo lvcreate -s -n snap1 -L 2G /dev/vg_data/lv_app`

### Software RAID (mdadm)
```bash
sudo mdadm --create /dev/md0 --level=1 --raid-devices=2 /dev/sdb /dev/sdc
cat /proc/mdstat
sudo mdadm --detail /dev/md0
```
| RAID | Min disks | Redundancy |
|------|-----------|------------|
| 0 | 2 | None (speed) |
| 1 | 2 | Mirror |
| 5 | 3 | 1 disk |
| 6 | 4 | 2 disks |
| 10 | 4 | Mirror + stripe |

### Check & repair
```bash
sudo umount /dev/sdb1 && sudo fsck -f /dev/sdb1
sudo xfs_repair /dev/sdb1
sudo smartctl -a /dev/sda       # disk health (smartmontools)
```

### Swap
```bash
sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile
sudo mkswap /swapfile && sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
swapon --show
```

### Network storage
```bash
sudo mount -t nfs server:/export /mnt/nfs
sudo mount -t cifs //server/share /mnt/smb -o username=user
```

### Scripts
- [`scripts/disk-report.sh`](scripts/disk-report.sh) - usage, inodes, largest dirs
- [`scripts/find-large-files.sh`](scripts/find-large-files.sh) - biggest files under a path
- [`scripts/backup-rsync.sh`](scripts/backup-rsync.sh) - rotating rsync snapshots with hard links
