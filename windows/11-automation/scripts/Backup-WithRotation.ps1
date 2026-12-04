<#
.SYNOPSIS  Zip a folder into a dated archive and keep only the newest N archives.
.EXAMPLE   .\Backup-WithRotation.ps1 -Source D:\Data -BackupDir E:\Backups -Keep 7
#>
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$Source,
    [Parameter(Mandatory)][string]$BackupDir,
    [int]$Keep = 7
)
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
$base = Split-Path $Source -Leaf
$zip  = Join-Path $BackupDir ("{0}-{1:yyyyMMdd-HHmmss}.zip" -f $base, (Get-Date))
Compress-Archive -Path $Source -DestinationPath $zip
(Get-FileHash $zip -Algorithm SHA256).Hash | Out-File "$zip.sha256"
"Created $zip"

Get-ChildItem $BackupDir -Filter "$base-*.zip" | Sort-Object LastWriteTime -Descending | Select-Object -Skip $Keep | ForEach-Object {
    Remove-Item $_.FullName, "$($_.FullName).sha256" -Force -ErrorAction SilentlyContinue
    "Removed old backup: $($_.Name)"
}
