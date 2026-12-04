<#
.SYNOPSIS  Install a baseline set of admin tools with winget.
.EXAMPLE   .\Install-Baseline.ps1
#>
[CmdletBinding(SupportsShouldProcess)]
param()
$apps = @(
    'Git.Git',
    'Microsoft.VisualStudioCode',
    'Microsoft.PowerShell',
    '7zip.7zip',
    'Notepad++.Notepad++',
    'Microsoft.Sysinternals.ProcessExplorer',
    'WiresharkFoundation.Wireshark',
    'PuTTY.PuTTY'
)
foreach ($id in $apps) {
    if ($PSCmdlet.ShouldProcess($id, 'winget install')) {
        winget install --id $id -e --accept-package-agreements --accept-source-agreements
    }
}
