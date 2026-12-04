<#
.SYNOPSIS  Update everything winget (and choco, if present) knows about.
#>
winget upgrade --all --accept-package-agreements --accept-source-agreements
if (Get-Command choco -ErrorAction SilentlyContinue) { choco upgrade all -y }
