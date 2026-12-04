<#
.SYNOPSIS  List the N largest files under a path.
.EXAMPLE   .\Find-LargeFiles.ps1 -Path C:\Users -Count 20
#>
param([string]$Path = 'C:\', [int]$Count = 20)
Get-ChildItem -Path $Path -Recurse -File -ErrorAction SilentlyContinue |
    Sort-Object Length -Descending | Select-Object -First $Count FullName, @{n='MB';e={[math]::Round($_.Length/1MB,1)}} | Format-Table -AutoSize -Wrap
