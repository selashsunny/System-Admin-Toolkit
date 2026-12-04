# Boot Failure & Recovery

## Boot to rescue/emergency mode
In GRUB press `e`, find the line starting `linux`, append one of:
- `systemd.unit=rescue.target` - single-user with services
- `systemd.unit=emergency.target` - minimal, root FS read-only
- `init=/bin/bash` - last resort (then `mount -o remount,rw /`)

## Common issues
| Symptom | Fix |
|---------|-----|
| Dropped to emergency shell after fstab edit | Fix/comment bad entry: `mount -o remount,rw /` then edit `/etc/fstab` |
| Forgot root/user password | Boot with `rd.break` (RHEL) or `init=/bin/bash`, `passwd`, `touch /.autorelabel` on SELinux |
| GRUB missing/corrupt | Boot live USB → mount root → `grub-install /dev/sdX && update-grub` |
| Kernel panic after update | Choose older kernel under "Advanced options" in GRUB |
| Filesystem errors | Live USB → `fsck -f /dev/sdXN` (unmounted) |

## Chroot repair from a live USB
```bash
sudo mount /dev/sdXN /mnt
for d in dev proc sys run; do sudo mount --bind /$d /mnt/$d; done
sudo chroot /mnt
update-grub ; grub-install /dev/sdX ; exit
```

## Analyse slow boot
```bash
systemd-analyze ; systemd-analyze blame ; systemd-analyze critical-chain
journalctl -b -1          # logs from previous boot
```
