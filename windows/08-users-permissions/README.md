# 👤 Windows Users, Groups & Permissions

## Level: Beginner → Intermediate

### Local users and groups
```powershell
Get-LocalUser ; Get-LocalGroup ; Get-LocalGroupMember Administrators
New-LocalUser -Name alice -Password (Read-Host -AsSecureString) -FullName "Alice" -PasswordNeverExpires:$false
Add-LocalGroupMember -Group "Remote Desktop Users" -Member alice
Disable-LocalUser alice ; Enable-LocalUser alice ; Remove-LocalUser alice
net user alice /active:no
whoami /groups ; whoami /priv
```

### Active Directory (RSAT module `ActiveDirectory`)
```powershell
Get-ADUser -Filter * -Properties LastLogonDate | Select Name, Enabled, LastLogonDate
New-ADUser -Name "Alice Smith" -SamAccountName asmith -UserPrincipalName asmith@corp.local -Path "OU=Staff,DC=corp,DC=local" -AccountPassword (Read-Host -AsSecureString) -Enabled $true
Add-ADGroupMember -Identity "IT-Admins" -Members asmith
Unlock-ADAccount asmith
Set-ADAccountPassword asmith -Reset
Search-ADAccount -AccountInactive -TimeSpan 90.00:00:00 -UsersOnly
Get-ADGroupMember "Domain Admins"
```

### NTFS permissions
```powershell
Get-Acl D:\Data | Format-List
icacls D:\Data
icacls D:\Data /grant "DOMAIN\Staff:(OI)(CI)M"       # Modify, inherit to files/folders
icacls D:\Data /remove "Everyone"
icacls D:\Data /inheritance:r                         # remove inherited rules
icacls D:\Data /save perms.txt /t ; icacls D:\ /restore perms.txt   # backup/restore ACLs
takeown /F D:\Old /R /D Y
```
| Letter | Meaning |
|--------|---------|
| F | Full control |
| M | Modify |
| RX | Read & execute |
| R | Read |
| W | Write |
| (OI)(CI) | Apply to files and subfolders |

**Best practice (AGDLP):** Accounts → Global groups → Domain Local groups → Permissions. Grant to groups, not individuals. Share permissions + NTFS permissions: the *most restrictive* wins.

### UAC & elevation
```powershell
Start-Process powershell -Verb RunAs
([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
```

### Password & lockout policy
```powershell
net accounts
Get-ADDefaultDomainPasswordPolicy
```

### Linux ↔ Windows
| Linux | Windows |
|-------|---------|
| `useradd` | `New-LocalUser` / `New-ADUser` |
| `usermod -aG` | `Add-LocalGroupMember` / `Add-ADGroupMember` |
| `chmod` / `chown` | `icacls` / `takeown` |
| `sudo` | UAC "Run as administrator" |

### Scripts
- [`scripts/User-Audit.ps1`](scripts/User-Audit.ps1) - local account review
- [`scripts/Bulk-Add-Users.ps1`](scripts/Bulk-Add-Users.ps1) - create local users from CSV
- [`scripts/Folder-Permissions-Report.ps1`](scripts/Folder-Permissions-Report.ps1) - who can access a folder
