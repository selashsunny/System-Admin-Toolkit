<#
.SYNOPSIS  Volume usage and top-level folder sizes.
.EXAMPLE   .\Disk-Report.ps1 -Path C:\
#>
param([string]$Path = 'C:\')
"== Volumes =="
Get-Volume | Where-Object DriveLetter | Select-Object DriveLetter, FileSystemLabel, FileSystem,
    @{n='SizeGB';e={[math]::Round($_.Size/1GB,1)}},
    @{n='FreeGB';e={[math]::Round($_.SizeRemaining/1GB,1)}},
    @{n='Free%';e={if ($_.Size) {[math]::Round(100*$_.SizeRemaining/$_.Size,1)}}} | Format-Table -AutoSize
"== Largest folders under $Path (this can take a while) =="
Get-ChildItem $Path -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    $size = (Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
    [pscustomobject]@{ Folder = $_.FullName; GB = [math]::Round($size/1GB, 2) }
} | Sort-Object GB -Descending | Select-Object -First 15 | Format-Table -AutoSize
