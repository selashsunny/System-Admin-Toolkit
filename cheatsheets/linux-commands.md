# 🐧 Linux Command Cheat Sheet

## Files & directories
| Command | Purpose |
|---------|---------|
| `ls -lah` | List with details, hidden files |
| `cd`, `pwd` | Change / show directory |
| `cp -a`, `mv`, `rm -r` | Copy, move, delete |
| `mkdir -p`, `touch` | Create dir / file |
| `ln -s target link` | Symbolic link |
| `find / -name x` | Find files |
| `locate`, `which`, `whereis` | Locate files/commands |
| `tar -czf a.tgz dir` / `tar -xzf a.tgz` | Archive / extract |
| `du -sh *`, `df -h` | Sizes |

## Text
`cat less head tail -f grep -rn sed awk cut sort uniq -c wc -l tr diff tee xargs`

## System
`uname -a · uptime · free -h · lscpu · lsblk · lsusb · lspci · dmesg · journalctl · timedatectl · hostnamectl`

## Processes & services
`ps aux · top/htop · kill/pkill · systemctl status|start|stop|enable · journalctl -u svc · nice/renice`

## Network
`ip a · ip r · ss -tulpn · ping · traceroute · dig · curl -I · wget · nc -zv · tcpdump · ufw/firewall-cmd`

## Users & permissions
`id · useradd · usermod -aG · passwd · chmod · chown · setfacl · sudo -l · visudo · last`

## Disk
`fdisk -l · parted · mkfs.ext4 · mount/umount · blkid · lvcreate · mdadm · fsck · smartctl`

## Packages
`apt update/upgrade/install/remove · dnf install/upgrade · dpkg -l · rpm -qa`

## Shell productivity
| Shortcut | Action |
|----------|--------|
| `Ctrl+C` / `Ctrl+Z` | Interrupt / suspend |
| `Ctrl+R` | Search history |
| `Ctrl+A` / `Ctrl+E` | Line start / end |
| `!!` | Repeat last command (`sudo !!`) |
| `Tab` | Autocomplete |
| `cmd1 && cmd2` / `cmd1 \|\| cmd2` / `cmd1 ; cmd2` | Run if OK / if fail / always |
| `cmd > f` / `>> f` / `2>&1` / `&> f` | Redirect |
| `$(cmd)` | Command substitution |
