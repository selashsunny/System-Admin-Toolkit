@echo off
rem SysAdmin Toolkit launcher for Windows - starts toolkit.sh using Git Bash.
setlocal
cd /d "%~dp0"
set "CHERE_INVOKING=1"
set "GITBASH="
if exist "%ProgramFiles%\Git\bin\bash.exe" set "GITBASH=%ProgramFiles%\Git\bin\bash.exe"
if exist "%ProgramFiles(x86)%\Git\bin\bash.exe" set "GITBASH=%ProgramFiles(x86)%\Git\bin\bash.exe"
if exist "%LocalAppData%\Programs\Git\bin\bash.exe" set "GITBASH=%LocalAppData%\Programs\Git\bin\bash.exe"

if defined GITBASH (
    "%GITBASH%" --login toolkit.sh %*
    goto :end
)
echo.
echo Git Bash was not found. Install Git for Windows, then run this file again:
echo     winget install --id Git.Git -e
echo.
echo (Alternative: open WSL and run ./toolkit.sh)
pause
:end
endlocal
