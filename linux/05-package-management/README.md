# 📦 Package Management

## Level: Beginner

| Task | Debian/Ubuntu (apt) | RHEL/Rocky/Fedora (dnf) | Arch (pacman) | openSUSE (zypper) |
|------|---------------------|--------------------------|---------------|-------------------|
| Refresh index | `apt update` | `dnf makecache` | `pacman -Sy` | `zypper refresh` |
| Upgrade all | `apt upgrade` | `dnf upgrade` | `pacman -Syu` | `zypper update` |
| Install | `apt install pkg` | `dnf install pkg` | `pacman -S pkg` | `zypper install pkg` |
| Remove | `apt remove pkg` | `dnf remove pkg` | `pacman -R pkg` | `zypper remove pkg` |
| Purge config | `apt purge pkg` | - | `pacman -Rns pkg` | - |
| Search | `apt search x` | `dnf search x` | `pacman -Ss x` | `zypper search x` |
| Info | `apt show pkg` | `dnf info pkg` | `pacman -Si pkg` | `zypper info pkg` |
| List installed | `apt list --installed` | `dnf list installed` | `pacman -Q` | `zypper se -i` |
| Which pkg owns file | `dpkg -S /path` | `rpm -qf /path` | `pacman -Qo /path` | `rpm -qf /path` |
| Clean cache | `apt clean` | `dnf clean all` | `pacman -Sc` | `zypper clean` |
| Remove unused | `apt autoremove` | `dnf autoremove` | `pacman -Qdtq \| pacman -Rns -` | - |

### Low-level tools
```bash
dpkg -i pkg.deb ; dpkg -l | grep nginx ; dpkg -L nginx
rpm -ivh pkg.rpm ; rpm -qa | grep nginx ; rpm -ql nginx
```

### Repositories
```bash
# Debian/Ubuntu
cat /etc/apt/sources.list /etc/apt/sources.list.d/*
sudo add-apt-repository ppa:user/ppa
# RHEL family
dnf repolist ; ls /etc/yum.repos.d/
sudo dnf config-manager --add-repo https://example.com/repo.repo
```

### Version pinning / holding
```bash
sudo apt-mark hold nginx           # keep version
sudo dnf versionlock add nginx     # needs dnf-plugin-versionlock
```

### Universal package formats
```bash
sudo snap install code --classic
flatpak install flathub org.videolan.VLC
```

### Automatic security updates
```bash
# Ubuntu/Debian
sudo apt install unattended-upgrades && sudo dpkg-reconfigure -plow unattended-upgrades
# RHEL family
sudo dnf install dnf-automatic && sudo systemctl enable --now dnf-automatic.timer
```

### Scripts
- [`scripts/update-system.sh`](scripts/update-system.sh) - distro-aware update helper
- [`scripts/list-installed-since.sh`](scripts/list-installed-since.sh) - what was installed recently

### Troubleshooting
- *Lock error* (`Could not get lock /var/lib/dpkg/lock`): another apt is running. Wait, check `ps aux | grep -E 'apt|dpkg'`.
- *Broken packages*: `sudo apt --fix-broken install`, `sudo dpkg --configure -a`.
- *GPG key error*: re-import the repo's signing key into `/etc/apt/keyrings/`.
