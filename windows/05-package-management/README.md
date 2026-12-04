# 📦 Windows Package Management

## winget (built-in on modern Windows)
```powershell
winget search vscode
winget install --id Microsoft.VisualStudioCode -e
winget list
winget upgrade                    # show updates
winget upgrade --all
winget uninstall --id Git.Git
winget export -o apps.json        # backup app list
winget import -i apps.json        # restore on new PC
```

## Chocolatey
```powershell
choco install git vscode 7zip -y
choco upgrade all -y
choco list --local-only
choco uninstall git -y
```

## Scoop (user-level, no admin)
```powershell
scoop install git
scoop update *
scoop bucket add extras
```

## PowerShell modules
```powershell
Find-Module PSScriptAnalyzer
Install-Module PSScriptAnalyzer -Scope CurrentUser
Update-Module ; Get-InstalledModule
```

## Windows Update from the CLI
```powershell
Install-Module PSWindowsUpdate -Scope CurrentUser
Get-WindowsUpdate
Install-WindowsUpdate -AcceptAll -AutoReboot
Get-HotFix
```

## Installers (MSI/EXE)
```powershell
msiexec /i app.msi /qn /norestart
Start-Process .\setup.exe -ArgumentList '/S' -Wait
Get-Package | Select Name, Version        # installed software
```

## Linux equivalents
| Linux | Windows |
|-------|---------|
| `apt install x` | `winget install x` / `choco install x` |
| `apt upgrade` | `winget upgrade --all` |
| `apt remove x` | `winget uninstall x` |
| `apt search x` | `winget search x` |

### Scripts
- [`scripts/Install-Baseline.ps1`](scripts/Install-Baseline.ps1) - install a standard admin toolset
- [`scripts/Update-All.ps1`](scripts/Update-All.ps1) - update winget/choco apps
