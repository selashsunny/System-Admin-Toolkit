# 🐧 Linux System Administration

## Level: Beginner → Intermediate

### Know your system
```bash
uname -a                 # kernel + architecture
cat /etc/os-release      # distro and version
hostnamectl              # hostname, OS, kernel, virtualization
uptime                   # load averages
lscpu                    # CPU info
free -h                  # memory
df -h                    # disk usage
lsblk                    # block devices
lsusb; lspci             # hardware
dmesg | tail             # recent kernel messages
```

### Filesystem layout (FHS)
| Path | Purpose |
|------|---------|
| `/etc` | System configuration |
| `/var` | Variable data (logs, spool, caches) |
| `/home` | User home directories |
| `/usr` | Installed programs and libraries |
| `/opt` | Third-party software |
| `/tmp` | Temporary files (cleared on reboot) |
| `/proc`, `/sys` | Virtual filesystems exposing kernel info |
| `/dev` | Device files |
| `/boot` | Kernel and bootloader |

### Everyday navigation
```bash
pwd; ls -lah; cd /var/log; cd -; cd ~
cp -a src dst            # copy preserving attributes
mv old new; rm -rf dir   # careful with rm -rf!
find / -name "*.conf" -mtime -1 2>/dev/null
grep -rn "error" /var/log/
locate filename          # needs `updatedb`
```

### Time & locale
```bash
timedatectl
sudo timedatectl set-timezone Asia/Kolkata
sudo timedatectl set-ntp true
localectl
```

### Hostname
```bash
sudo hostnamectl set-hostname server01
```

### Boot process (high level)
`BIOS/UEFI → bootloader (GRUB) → kernel + initramfs → systemd (PID 1) → targets/services → login`

```bash
systemctl get-default
sudo systemctl set-default multi-user.target   # no GUI
journalctl -b                                  # logs from this boot
systemd-analyze blame                          # what slowed boot
```

### Scripts
- [`scripts/system-info.sh`](scripts/system-info.sh) - one-page system summary
- [`scripts/health-check.sh`](scripts/health-check.sh) - CPU/RAM/disk/service health with thresholds

### 🚀 Pro tips
- Use `man`, `--help` and `tldr` constantly.
- Prefer `sudo` over logging in as root.
- Keep `/etc` under version control with `etckeeper`.
