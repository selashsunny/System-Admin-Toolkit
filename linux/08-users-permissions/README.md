# 👤 Users, Groups & Permissions

## Level: Beginner → Intermediate

### Users & groups
```bash
id ; whoami ; groups ; who ; w ; last
sudo useradd -m -s /bin/bash -G sudo alice     # create with home dir
sudo passwd alice
sudo usermod -aG docker alice                  # add to group (-a is critical!)
sudo usermod -L alice                          # lock account
sudo userdel -r alice                          # delete + home
sudo groupadd devs ; sudo gpasswd -d alice devs
sudo chage -l alice ; sudo chage -M 90 alice   # password aging
```
Important files: `/etc/passwd`, `/etc/shadow`, `/etc/group`, `/etc/sudoers` (edit with `visudo`).

### Permissions
```
-rwxr-xr-- 1 alice devs 1234 Jan 1 file
 │└┬┘└┬┘└┬┘
 │ │  │  └ others: r--  (4)
 │ │  └─── group:  r-x  (5)
 │ └────── owner:  rwx  (7)
 └──────── type (- file, d dir, l link)
```
| Perm | File | Directory |
|------|------|-----------|
| r (4) | read | list names |
| w (2) | modify | create/delete entries |
| x (1) | execute | enter (cd) |

```bash
chmod 750 file ; chmod u+x,g-w,o= file ; chmod -R 755 dir
chown alice:devs file ; chown -R www-data: /var/www
umask                       # default permission mask (022 typical)
```

### Special bits
| Bit | Octal | Effect |
|-----|-------|--------|
| setuid | 4000 | Run as file owner (e.g. `passwd`) |
| setgid | 2000 | Run as group / new files inherit dir group |
| sticky | 1000 | Only owner can delete in dir (`/tmp`) |

```bash
sudo chmod 2775 /srv/shared       # shared team directory
sudo chmod +t /srv/dropbox
```

### ACLs (finer control)
```bash
sudo setfacl -m u:bob:rw file
sudo setfacl -R -m g:devs:rx /srv/project
getfacl file
sudo setfacl -b file              # remove ACLs
```

### sudo
```bash
sudo visudo -f /etc/sudoers.d/alice
# alice ALL=(ALL) NOPASSWD: /usr/bin/systemctl restart nginx
sudo -l                           # what can I run?
```

### Scripts
- [`scripts/user-audit.sh`](scripts/user-audit.sh) - review accounts, shells, sudoers, stale logins
- [`scripts/bulk-add-users.sh`](scripts/bulk-add-users.sh) - create users from a CSV
- [`scripts/fix-web-perms.sh`](scripts/fix-web-perms.sh) - sane permissions for a web root
