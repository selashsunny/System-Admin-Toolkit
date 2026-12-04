# 💾 Windows Storage & Filesystems

## Level: Intermediate

### Inspect
```powershell
Get-Disk ; Get-Partition ; Get-Volume
Get-PhysicalDisk | Select FriendlyName, MediaType, HealthStatus, Size
Get-PSDrive -PSProvider FileSystem
fsutil volume diskfree C:
```

### Initialize and format a new disk ⚠️ erases the selected disk
```powershell
Get-Disk | Where PartitionStyle -eq 'RAW'
Initialize-Disk -Number 1 -PartitionStyle GPT
New-Partition -DiskNumber 1 -UseMaximumSize -AssignDriveLetter | Format-Volume -FileSystem NTFS -NewFileSystemLabel "Data"
```

### Resize
```powershell
Get-PartitionSupportedSize -DriveLetter D
Resize-Partition -DriveLetter D -Size 100GB
```

### Filesystems
| FS | Use |
|----|-----|
| NTFS | Default: permissions, compression, encryption, quotas |
| ReFS | Resilient (Storage Spaces, Hyper-V) |
| exFAT | Removable media across OSes |
| FAT32 | Legacy/UEFI boot (ESP), 4 GB file limit |

### Health & repair
```powershell
Repair-Volume -DriveLetter C -Scan
chkdsk C: /f /r            # schedules at reboot for system drive
Optimize-Volume -DriveLetter C -ReTrim -Verbose      # SSD TRIM
Get-StorageReliabilityCounter -PhysicalDisk (Get-PhysicalDisk | Select -First 1)
```

### Cleanup
```powershell
cleanmgr /sagerun:1
Dism /Online /Cleanup-Image /StartComponentCleanup /ResetBase
Get-ChildItem C:\ -Directory | ForEach { [pscustomobject]@{Dir=$_.Name; GB=[math]::Round(((Get-ChildItem $_.FullName -Recurse -File -EA 0 | Measure Length -Sum).Sum)/1GB,2)} } | Sort GB -desc
```

### Storage Spaces, shares, quotas
```powershell
Get-StoragePool ; Get-VirtualDisk
New-SmbShare -Name Data -Path D:\Data -FullAccess Everyone   # tighten in real use!
Install-WindowsFeature FS-Resource-Manager    # Server: FSRM quotas & screening
```

### Backup / restore
```powershell
wbadmin start backup -backupTarget:E: -include:C: -quiet
robocopy C:\Data D:\Backup /MIR /R:2 /W:5 /LOG:C:\backup.log
vssadmin list shadows
```

### Scripts
- [`scripts/Disk-Report.ps1`](scripts/Disk-Report.ps1) - volumes, free %, biggest folders
- [`scripts/Find-LargeFiles.ps1`](scripts/Find-LargeFiles.ps1) - largest files under a path
- [`scripts/Backup-Robocopy.ps1`](scripts/Backup-Robocopy.ps1) - mirror backup with logging
