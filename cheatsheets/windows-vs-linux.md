# 🔄 Linux ↔ Windows (PowerShell) Cheat Map

| Task | Linux | Windows PowerShell |
|------|-------|--------------------|
| List files | `ls -la` | `Get-ChildItem -Force` (`ls`, `dir`) |
| Current dir | `pwd` | `Get-Location` (`pwd`) |
| Copy / move / delete | `cp / mv / rm` | `Copy-Item / Move-Item / Remove-Item` |
| View file | `cat file` | `Get-Content file` |
| Follow log | `tail -f log` | `Get-Content log -Wait -Tail 20` |
| Search text | `grep pattern f` | `Select-String pattern f` |
| Find files | `find / -name x` | `Get-ChildItem -Recurse -Filter x` |
| Processes | `ps aux` | `Get-Process` |
| Kill process | `kill -9 PID` | `Stop-Process -Id PID -Force` |
| Services | `systemctl status x` | `Get-Service x` |
| Restart service | `systemctl restart x` | `Restart-Service x` |
| Disk usage | `df -h` | `Get-Volume` / `Get-PSDrive` |
| Folder size | `du -sh dir` | `(gci dir -r \| measure Length -sum).Sum` |
| Memory | `free -h` | `Get-CimInstance Win32_OperatingSystem` |
| IP config | `ip a` | `Get-NetIPAddress` / `ipconfig` |
| Routes | `ip route` | `Get-NetRoute` / `route print` |
| DNS lookup | `dig x` | `Resolve-DnsName x` |
| Port check | `nc -zv h p` | `Test-NetConnection h -Port p` |
| Listening ports | `ss -tulpn` | `Get-NetTCPConnection -State Listen` |
| Firewall | `ufw allow 80` | `New-NetFirewallRule -DisplayName x -LocalPort 80 -Protocol TCP -Action Allow -Direction Inbound` |
| Users | `useradd / id` | `New-LocalUser / whoami` |
| Permissions | `chmod / chown` | `icacls / takeown` |
| Install package | `apt install x` | `winget install x` |
| Logs | `journalctl -u x` | `Get-WinEvent -LogName System` |
| Schedule | `cron / systemd timer` | `Register-ScheduledTask` |
| Remote shell | `ssh host` | `Enter-PSSession host` / `ssh host` |
| Run elevated | `sudo cmd` | `Start-Process -Verb RunAs` |
| Env var | `export A=1` / `$A` | `$env:A = 1` |
| Edit PATH | `~/.bashrc` | `[Environment]::SetEnvironmentVariable(...)` |
| Hosts file | `/etc/hosts` | `C:\Windows\System32\drivers\etc\hosts` |
| Config location | `/etc` | Registry / `C:\ProgramData` |
| Task manager | `top` / `htop` | `taskmgr` |
| Package of tool | `man cmd` | `Get-Help cmd -Examples` |

### Path & line-ending notes
`/` vs `\` · case-sensitive vs insensitive · LF vs CRLF (use `.gitattributes` or `git config core.autocrlf`).
