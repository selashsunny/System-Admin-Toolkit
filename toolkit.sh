#!/usr/bin/env bash
#
# toolkit.sh - ONE friendly launcher for the whole SysAdmin Toolkit.
#
# Run it from the repo root:   ./toolkit.sh        (or: bash toolkit.sh)
#
# What it does
#   * Finds every Linux (.sh) and Windows (.ps1) script in the repo by itself
#   * Asks for each option with defaults, shows what will run, then runs it
#   * Lets you read every note, troubleshooting guide, lab and cheat sheet
#   * Lets you view / copy the config + example files (systemd, nginx, ssh...)
#   * Searches the whole repo, remembers what you ran, can log output
#
# Where it works
#   Linux, WSL, macOS (limited)  -> runs the Linux scripts with bash
#   Windows (Git Bash)           -> runs the Windows scripts with powershell.exe
#   WSL                          -> runs BOTH (Windows scripts via powershell.exe)
#
# Keys: arrows or j/k move, Enter select, / filter, q back, Q quit, 1-9 jump.
# Options: see ./toolkit.sh --help
#
set -o pipefail
shopt -s nullglob

readonly VERSION="1.0.0"

if (( BASH_VERSINFO[0] < 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] < 2) )); then
    echo "toolkit.sh needs bash 4.2 or newer (found $BASH_VERSION)." >&2
    echo "macOS: 'brew install bash'.  Windows: use Git Bash or WSL." >&2
    exit 1
fi

# ------------------------------------------------------------------ locate repo
SELF="${BASH_SOURCE[0]}"
while [[ -L $SELF ]]; do
    _d=$(cd -P "$(dirname "$SELF")" && pwd); SELF=$(readlink "$SELF")
    [[ $SELF == /* ]] || SELF="$_d/$SELF"
done
ROOT="${TOOLKIT_ROOT:-$(cd -P "$(dirname "$SELF")" && pwd)}"
if [[ ! -d $ROOT/linux || ! -d $ROOT/windows ]]; then
    echo "Cannot find the toolkit folders (linux/, windows/) next to toolkit.sh." >&2
    echo "Keep toolkit.sh in the repo root, or set TOOLKIT_ROOT=/path/to/sysadmin-toolkit" >&2
    exit 1
fi
STATE_DIR="${TOOLKIT_HOME:-$HOME/.sysadmin-toolkit}"
HIST_FILE="$STATE_DIR/history"
CONF_FILE="$STATE_DIR/config"
LOG_DIR="$STATE_DIR/logs"

# ------------------------------------------------------------------ CLI options
usage() {
    cat <<'EOF'
SysAdmin Toolkit launcher

Usage:
  ./toolkit.sh                     interactive menu (default)
  ./toolkit.sh --list              list every script with risk + description
  ./toolkit.sh --run NAME [ARGS]   run one script directly, no questions asked
                                   e.g. --run port-check example.com:443
  ./toolkit.sh --doctor            show what this machine can run
  ./toolkit.sh --version

Options:
  --plain        numbered menus instead of arrow keys (for odd terminals / logs)
  --no-color     disable colors (also honours NO_COLOR)
  --os linux|windows   with --run/--list: pick which family of scripts

Environment:
  TOOLKIT_ROOT   repo location if toolkit.sh was moved
  TOOLKIT_HOME   where history/logs live (default ~/.sysadmin-toolkit)
EOF
}

MODE=menu; PLAIN=0; NOCOLOR=0; CLI_OS=""; RUN_NAME=""; RUN_ARGS=()
while (( $# )); do
    case $1 in
        -h|--help)    usage; exit 0 ;;
        -V|--version) echo "toolkit.sh $VERSION"; exit 0 ;;
        --plain)      PLAIN=1 ;;
        --no-color)   NOCOLOR=1 ;;
        --list)       MODE=list ;;
        --doctor)     MODE=doctor ;;
        --os)         CLI_OS=${2:-}; shift ;;
        --run)        MODE=run; shift; RUN_NAME=${1:-}; shift; RUN_ARGS=("$@"); break ;;
        *)            echo "Unknown option: $1 (try --help)" >&2; exit 2 ;;
    esac
    shift
done

# ------------------------------------------------------------------ platform
detect_platform() {
    case "$(uname -s 2>/dev/null)" in
        Linux)
            if grep -qi microsoft /proc/version 2>/dev/null; then PLATFORM=wsl; PLAT_LABEL="Linux (WSL)"
            else PLATFORM=linux; PLAT_LABEL="Linux"; fi
            HOST_FAMILY=linux ;;
        Darwin)                PLATFORM=macos;   PLAT_LABEL="macOS";            HOST_FAMILY=linux ;;
        MINGW*|MSYS*|CYGWIN*)  PLATFORM=gitbash; PLAT_LABEL="Windows (Git Bash)"; HOST_FAMILY=windows ;;
        *)                     PLATFORM=unknown; PLAT_LABEL="Unknown OS";       HOST_FAMILY=linux ;;
    esac
    PS_BIN=""
    local c
    if [[ $PLATFORM == gitbash || $PLATFORM == wsl ]]; then
        for c in powershell.exe pwsh.exe pwsh; do command -v "$c" >/dev/null 2>&1 && { PS_BIN=$c; break; }; done
    else
        command -v pwsh >/dev/null 2>&1 && PS_BIN=pwsh
    fi
}
detect_platform

ANSI=0; [[ -t 0 && -t 1 && ${TERM:-} != dumb ]] && (( ! PLAIN )) && ANSI=1
COLOR=0; (( ANSI )) && [[ -z ${NO_COLOR:-} ]] && (( ! NOCOLOR )) && COLOR=1
[[ -t 1 && -z ${NO_COLOR:-} && ${TERM:-} != dumb ]] && (( ! NOCOLOR )) && COLOR=1

setup_style() {
    C_RST=""; C_B=""; C_DIM=""; C_RED=""; C_GRN=""; C_YEL=""; C_CYN=""; C_MAG=""; C_REV=""; EL=""
    if (( COLOR )); then
        C_RST=$'\e[0m'; C_B=$'\e[1m'; C_DIM=$'\e[2m'; C_RED=$'\e[31m'; C_GRN=$'\e[32m'
        C_YEL=$'\e[33m'; C_CYN=$'\e[36m'; C_MAG=$'\e[35m'; C_REV=$'\e[7m'
    fi
    (( ANSI )) && EL=$'\e[K'
    if [[ ${LC_ALL:-${LC_CTYPE:-${LANG:-}}} =~ [Uu][Tt][Ff]-?8 || $PLATFORM == gitbash ]]; then
        G_SEL="▶"; G_RUN="▶"; G_CFG="⚙"; G_DOC="≡"; G_HR="─"; G_UP="↑↓"; G_DOT="·"
    else
        G_SEL=">"; G_RUN=">"; G_CFG="*"; G_DOC="-"; G_HR="-"; G_UP="up/down"; G_DOT="|"
    fi
}
setup_style

# ------------------------------------------------------------------ helpers
WRAPPER=""
cleanup() {
    (( ANSI )) && printf '\e[?25h'
    printf '%s' "$C_RST"
    [[ -n $WRAPPER ]] && rm -f -- "$WRAPPER"
}
on_int() { cleanup; echo; exit 130; }
trap cleanup EXIT
trap on_int INT

have() { command -v "$1" >/dev/null 2>&1; }
term_size() {
    local s; s=$(stty size 2>/dev/null) || s="24 80"
    ROWS=${s% *}; COLS=${s#* }
    [[ $ROWS =~ ^[0-9]+$ ]] && (( ROWS > 0 )) || ROWS=24
    [[ $COLS =~ ^[0-9]+$ ]] && (( COLS > 0 )) || COLS=80
}
term_size
clear_screen() { if (( ANSI )); then printf '\e[2J\e[H'; else printf '\n'; fi; }
pause() { [[ -t 0 && $MODE == menu ]] || return 0; printf '\n  %sPress Enter to continue...%s' "$C_DIM" "$C_RST"; read -r _ || true; }
hr() { local w=$(( COLS < 72 ? COLS - 2 : 70 )) s="" i; for (( i=0; i<w; i++ )); do s+=$G_HR; done; printf '%s' "$s"; }
trim() { local v=$1; v=${v#"${v%%[![:space:]]*}"}; v=${v%"${v##*[![:space:]]}"}; printf '%s' "$v"; }
psq() { printf '%s' "${1//\'/\'\'}"; }          # PowerShell single-quote escaping
to_win() {
    case $PLATFORM in
        gitbash) cygpath -w -- "$1" ;;
        wsl)     wslpath -w -- "$1" ;;
        *)       printf '%s' "$1" ;;
    esac
}

ADMIN_WIN=""
win_admin() {
    [[ -z $ADMIN_WIN ]] && { net.exe session >/dev/null 2>&1 && ADMIN_WIN=1 || ADMIN_WIN=0; }
    (( ADMIN_WIN ))
}
host_privileged() {
    if [[ $PLATFORM == gitbash ]]; then win_admin; else (( EUID == 0 )); fi
}

# prompt with an editable default. Sets ANSWER. Returns 1 if the user typed "!"
ask() {
    local label=$1 def=${2-} hint=${3-}
    printf '  %s%s%s\n' "$C_B" "$label" "$C_RST"
    [[ -n $hint ]] && printf '  %s%s%s\n' "$C_DIM" "$hint" "$C_RST"
    if [[ -t 0 ]]; then
        read -e -r -p "  > " -i "$def" ANSWER || return 1
    else
        printf '  [%s] > ' "$def"; read -r ANSWER || return 1
        [[ -z $ANSWER ]] && ANSWER=$def
    fi
    ANSWER=$(trim "$ANSWER")
    [[ $ANSWER == '!' ]] && return 1
    return 0
}
# yes/no. returns 0=yes 1=no 2=cancel
ask_yn() {
    local label=$1 def=${2:-n} a hint
    [[ $def == y ]] && hint="[Y/n]" || hint="[y/N]"
    printf '  %s%s%s %s ' "$C_B" "$label" "$C_RST" "$hint"
    read -r a || return 2
    a=$(trim "${a:-$def}")
    [[ $a == '!' ]] && return 2
    [[ $a =~ ^[Yy] ]]
}
confirm() {  # confirm "question" [y|n]
    local a def=${2:-n} hint
    [[ $def == y ]] && hint="[Y/n]" || hint="[y/N]"
    printf '  %s %s ' "$1" "$hint"; read -r a || return 1
    a=${a:-$def}; [[ $a =~ ^[Yy] ]]
}
confirm_typed() {  # must type "yes"
    local a; printf '  %s (type %syes%s to continue) ' "$1" "$C_B" "$C_RST"; read -r a || return 1
    [[ $a == yes ]]
}

# split a typed line into words, honouring '...' and "..." (no shell expansion)
tokenize() {
    TOKENS=(); local s=$1 i ch cur="" q="" have=0
    for (( i=0; i<${#s}; i++ )); do
        ch=${s:i:1}
        if [[ -n $q ]]; then
            if [[ $ch == "$q" ]]; then q=""; else cur+=$ch; fi
        else
            case $ch in
                \'|\") q=$ch; have=1 ;;
                [[:space:]]) if (( have )); then TOKENS+=("$cur"); cur=""; have=0; fi ;;
                *) cur+=$ch; have=1 ;;
            esac
        fi
    done
    (( have )) && TOKENS+=("$cur")
    return 0
}

# ------------------------------------------------------------------ settings + history
mkdir -p "$STATE_DIR" 2>/dev/null
LOG_RUNS=0
load_settings() {
    [[ -f $CONF_FILE ]] || return 0
    local k v
    while IFS='=' read -r k v; do [[ $k == LOG_RUNS && $v =~ ^[01]$ ]] && LOG_RUNS=$v; done < "$CONF_FILE"
}
save_settings() { printf 'LOG_RUNS=%s\n' "$LOG_RUNS" > "$CONF_FILE" 2>/dev/null; }
load_settings

# ------------------------------------------------------------------ script catalog
SC_OS=(); SC_TOPIC=(); SC_DIR=(); SC_PATH=(); SC_NAME=(); SC_DESC=(); SC_USAGE=(); SC_REQ=()
CF_PATH=(); CF_TOPIC=()

pretty_topic() {  # 01-system-administration -> "01  System administration"
    local n=$1 num="" rest
    if [[ $n =~ ^([0-9]+)-(.*)$ ]]; then num=${BASH_REMATCH[1]}; rest=${BASH_REMATCH[2]}; else rest=$n; fi
    case $rest in
        services-processes)  rest="Services & processes" ;;
        storage-filesystems) rest="Storage & filesystems" ;;
        users-permissions)   rest="Users & permissions" ;;
        logging-monitoring)  rest="Logging & monitoring" ;;
        docker-containers)   rest="Docker & containers" ;;
        ssh-remote-admin)    rest="SSH & remote admin" ;;
        remote-admin)        rest="Remote administration" ;;
        powershell-scripting) rest="PowerShell scripting" ;;
        *) rest=${rest//-/ }; rest=${rest^} ;;
    esac
    printf '%s' "${num:+$num  }$rest"
}

parse_meta() {  # file -> DESC USAGE REQ (reads only the first lines, no forks)
    DESC=""; USAGE=""; REQ=0
    local f=$1 line c=0
    local re_sh='^#[[:space:]]+[A-Za-z0-9_.-]+[[:space:]]+-[[:space:]]+(.*)$' re_us='^#[[:space:]]*Usage:[[:space:]]*(.*)$'
    local re_sy='^\.SYNOPSIS[[:space:]]+(.*)$' re_ex='^\.EXAMPLE[[:space:]]+(.*)$'
    while IFS= read -r line && (( c++ < 16 )); do
        line=${line%$'\r'}
        if [[ $f == *.sh ]]; then
            [[ -z $DESC  && $line =~ $re_sh ]] && DESC=${BASH_REMATCH[1]}
            [[ -z $USAGE && $line =~ $re_us ]] && USAGE=${BASH_REMATCH[1]}
        else
            [[ -z $DESC  && $line =~ $re_sy ]] && DESC=${BASH_REMATCH[1]}
            [[ -z $USAGE && $line =~ $re_ex ]] && USAGE=${BASH_REMATCH[1]}
            [[ $line == '#Requires -RunAsAdministrator'* ]] && REQ=1
        fi
    done < "$f"
}

discover() {
    local os f dir topic name
    for os in linux windows; do
        for f in "$ROOT/$os"/*/scripts/*; do
            [[ -f $f ]] || continue
            dir=${f%/scripts/*}; topic=${dir##*/}; name=${f##*/}
            case $name in
                *.sh|*.ps1)
                    parse_meta "$f"
                    SC_OS+=("$os"); SC_TOPIC+=("$topic"); SC_DIR+=("$dir"); SC_PATH+=("$f")
                    SC_NAME+=("$name"); SC_DESC+=("$DESC"); SC_USAGE+=("$USAGE"); SC_REQ+=("$REQ") ;;
                *) CF_PATH+=("$f"); CF_TOPIC+=("$os/$topic") ;;
            esac
        done
    done
    for f in "$ROOT"/templates/*; do [[ -f $f ]] && { CF_PATH+=("$f"); CF_TOPIC+=("templates"); }; done
}
discover

find_script() {  # name [os] -> echoes index
    local want=${1,,} os=${2:-} i n
    want=${want%.sh}; want=${want%.ps1}
    for (( i=0; i<${#SC_NAME[@]}; i++ )); do
        [[ -n $os && ${SC_OS[i]} != "$os" ]] && continue
        n=${SC_NAME[i],,}; n=${n%.sh}; n=${n%.ps1}
        [[ $n == "$want" ]] && { echo "$i"; return 0; }
    done
    return 1
}

# ------------------------------------------------------------------ curated script knowledge
# Spec per prompt:  type|flag|label|default|required|safe
#   types: p value   l list(PS comma list)   r words   s yes/no switch   e env var   b scriptblock
#   required: 1 = must answer, 2 = pass even when empty
#   safe (switches): "on" = answering yes makes the run harmless (-WhatIf), "off" = answering no does
# Anything NOT listed here still shows up (auto-discovered) and gets a free-text arguments prompt.
M_RISK="?"; M_ROOT=0; M_SPECS=(); M_UNKNOWN=0; M_LONG=0
curate() {  # name
    M_RISK=R; M_ROOT=0; M_SPECS=(); M_UNKNOWN=0; M_LONG=0
    case ${1,,} in
    # ------------------------------ Linux
    system-info.sh|menu.sh|container-health.sh) ;;
    health-check.sh) M_SPECS=('e|CPU_MAX|CPU load limit (%)|80|0' 'e|MEM_MAX|Memory limit (%)|85|0' 'e|DISK_MAX|Disk limit (%)|90|0' 'r||Services that must be running (space separated, optional)||0') ;;
    bulk-rename.sh)  M_RISK=C; M_SPECS=('p||Folder|.|1' 'p||Text to replace||1' 'p||Replace it with (can be empty)||2' 's|--apply|Really rename the files? (no = dry-run preview)|n||off') ;;
    log-analyzer.sh) M_SPECS=('p||Access log file|/var/log/nginx/access.log|1') ;;
    net-diagnose.sh) M_SPECS=('p||Host to test|example.com|0') ;;
    ping-sweep.sh)   M_SPECS=('p||First three octets of your /24 network|192.168.1|1') ;;
    port-check.sh)   M_SPECS=('r||host:port targets (space separated)|example.com:443|1') ;;
    security-audit.sh|user-audit.sh|collect-diagnostics.sh) M_ROOT=2 ;;
    list-installed-since.sh) M_SPECS=('p||Days to look back|7|0') ;;
    update-system.sh) M_RISK=C; M_ROOT=1; M_SPECS=('s|--reboot-if-needed|Reboot afterwards if the system asks for it?|n') ;;
    service-watchdog.sh) M_RISK=C; M_ROOT=1; M_SPECS=('p||systemd service to keep alive|nginx|1') ;;
    top-processes.sh) M_SPECS=('p||How many processes|10|0') ;;
    backup-rsync.sh) M_RISK=C; M_SPECS=('p||Source folder||1' 'p||Backup folder||1' 'p||Days of snapshots to keep (optional)||0') ;;
    disk-report.sh)  M_ROOT=2; M_SPECS=('p||Path to analyse|/|0') ;;
    find-large-files.sh) M_SPECS=('p||Path to scan|/|0' 'p||How many files to list|20|0') ;;
    bulk-add-users.sh) M_RISK=C; M_ROOT=1; M_SPECS=('p||CSV file (username,fullname,group)||1') ;;
    fix-web-perms.sh)  M_RISK=C; M_ROOT=1; M_SPECS=('p||Web root folder|/var/www/site|1' 'p||Owner|deploy|1' 'p||Group|www-data|1') ;;
    run-on-hosts.sh) M_RISK=C; M_SPECS=('p||File with one host per line|hosts.txt|1' 'p||Command to run on every host|uptime|1') ;;
    setup-ssh-key.sh) M_RISK=C; M_SPECS=('p||user@host to install your key on||1') ;;
    docker-cleanup.sh) M_RISK=D; M_SPECS=('s|--yes|Skip the confirmation question inside the script?|n') ;;
    backup-with-rotation.sh) M_RISK=C; M_SPECS=('p||Source folder||1' 'p||Backup folder||1' 'p||How many backups to keep|7|0') ;;
    new-server-setup.sh) M_RISK=D; M_ROOT=1; M_SPECS=('p||New admin username||1' 'p||SSH PUBLIC key (ssh-ed25519 AAAA...)||1') ;;
    send-alert.sh)   M_RISK=C; M_SPECS=('e|ALERT_EMAIL|Email recipient (optional)||0' 'e|ALERT_WEBHOOK|Webhook URL for Slack/Discord/Teams (optional)||0' 'p||Message|Test alert from toolkit|1') ;;
    failed-logins.sh) M_ROOT=2; M_SPECS=('p||Hours to look back|24|0') ;;
    log-watch.sh)    M_ROOT=2; M_LONG=1; M_SPECS=('p||Log file to follow|/var/log/auth.log|1' 'p||Regex to match|Failed password|1' 'p||Handler command (optional)||0') ;;
    cert-expiry-check.sh) M_SPECS=('r||host[:port] list (space separated)|example.com|1') ;;
    # ------------------------------ Windows
    system-info.ps1|user-audit.ps1) ;;
    health-check.ps1) M_SPECS=('p|-CpuMax|CPU limit (%)|85|0' 'p|-MemMax|Memory limit (%)|85|0' 'p|-DiskMax|Disk limit (%)|90|0' 'l|-Services|Services that must be running (optional, e.g. Spooler W32Time)||0') ;;
    bulk-rename.ps1) M_RISK=C; M_SPECS=('p|-Path|Folder||1' 'p|-Old|Text to replace||1' 'p|-New|Replace it with (can be empty)||2' 's|-WhatIf|Preview only, change nothing?|y||on') ;;
    log-analyzer.ps1) M_SPECS=('p|-Path|Log file||1') ;;
    net-diagnose.ps1) M_SPECS=('p|-TargetHost|Host to test|example.com|0') ;;
    ping-sweep.ps1)  M_SPECS=('p|-Subnet|First three octets of your /24 network|192.168.1|1') ;;
    port-check.ps1)  M_SPECS=('r||host:port targets (space separated)|example.com:443|1') ;;
    failed-logons.ps1) M_ROOT=1; M_SPECS=('p|-Hours|Hours to look back|24|0') ;;
    security-audit.ps1|collect-diagnostics.ps1) M_ROOT=1 ;;
    install-baseline.ps1) M_RISK=C; M_ROOT=2; M_SPECS=('s|-WhatIf|Preview only, change nothing?|y||on') ;;
    update-all.ps1)  M_RISK=C; M_ROOT=2 ;;
    service-watchdog.ps1) M_RISK=C; M_ROOT=1; M_SPECS=('l|-Name|Service names to keep running (e.g. Spooler W3SVC)||1') ;;
    top-processes.ps1) M_SPECS=('p|-Count|How many processes|10|0') ;;
    backup-robocopy.ps1) M_RISK=D; M_SPECS=('p|-Source|Source folder||1' 'p|-Destination|Destination folder (extra files here get DELETED)||1' 's|-Preview|Preview only, copy/delete nothing?|y||on') ;;
    disk-report.ps1) M_SPECS=('p|-Path|Path to analyse|C:\|0') ;;
    find-largefiles.ps1) M_SPECS=('p|-Path|Path to scan|C:\|0' 'p|-Count|How many files to list|20|0') ;;
    bulk-add-users.ps1) M_RISK=C; M_ROOT=1; M_SPECS=('p|-CsvPath|CSV file||1' 's|-WhatIf|Preview only, change nothing?|y||on') ;;
    folder-permissions-report.ps1) M_SPECS=('p|-Path|Folder to report on||1' 's|-IncludeSubfolders|Include subfolders?|n') ;;
    enable-remotemanagement.ps1) M_RISK=C; M_ROOT=1; M_SPECS=('s|-EnableRdp|Also enable Remote Desktop?|n' 'p|-RdpAllowedFrom|Allow RDP from (LocalSubnet or CIDR)|LocalSubnet|0' 's|-WhatIf|Preview only, change nothing?|y||on') ;;
    run-onservers.ps1) M_RISK=C; M_SPECS=('p|-ServerList|Text file with one server per line||1' 'b|-ScriptBlock|PowerShell to run on each server (no braces)|Get-Service W32Time|1') ;;
    reset-windowsupdate.ps1) M_RISK=D; M_ROOT=1; M_SPECS=('s|-WhatIf|Preview only, change nothing?|y||on') ;;
    backup-withrotation.ps1) M_RISK=C; M_SPECS=('p|-Source|Source folder||1' 'p|-BackupDir|Backup folder||1' 'p|-Keep|How many backups to keep|7|0') ;;
    cleanup-oldfiles.ps1) M_RISK=D; M_SPECS=('p|-Path|Folder to clean||1' 'p|-Days|Delete files older than (days)|30|0' 's|-WhatIf|Preview only, delete nothing?|y||on') ;;
    new-workstation-setup.ps1) M_RISK=C; M_ROOT=1; M_SPECS=('p|-ComputerName|New computer name (optional)||0' 's|-WhatIf|Preview only, change nothing?|y||on') ;;
    register-dailytask.ps1) M_RISK=C; M_ROOT=1; M_SPECS=('p|-Name|Task name|NightlyBackup|1' 'p|-ScriptPath|Full path of the .ps1 to schedule||1' 'p|-At|Time of day (HH:mm)|02:30|0' 's|-WhatIf|Preview only, change nothing?|y||on') ;;
    event-summary.ps1) M_SPECS=('p|-Hours|Hours to look back|24|0') ;;
    perf-snapshot.ps1) M_SPECS=('p|-Samples|Number of samples|5|0' 'p|-Interval|Seconds between samples|2|0') ;;
    *) M_RISK="?"; M_UNKNOWN=1 ;;
    esac
}
risk_label() {
    case $M_RISK in
        R) printf '%sread-only%s' "$C_GRN" "$C_RST" ;;
        C) printf '%schanges the system%s' "$C_YEL" "$C_RST" ;;
        D) printf '%sdestructive / hard to undo%s' "$C_RED" "$C_RST" ;;
        *) printf '%sunknown - treated as "changes the system"%s' "$C_YEL" "$C_RST" ;;
    esac
}
risk_tag() {  # one-letter marker for lists
    case $1 in R) printf 'R' ;; C) printf 'C' ;; D) printf 'D' ;; *) printf '?' ;; esac
}

# ------------------------------------------------------------------ can this machine run it?
run_support() {  # os -> ok | warn:msg | no:msg
    case $1 in
        linux)
            case $PLATFORM in
                linux|wsl) echo ok ;;
                macos)     echo "warn:macOS: these scripts target Linux (systemctl, /proc, apt...). Some will fail." ;;
                gitbash)   if have wsl.exe; then echo ok; else echo "no:Linux scripts need Linux. Install WSL (wsl --install) or run toolkit.sh inside Linux/WSL."; fi ;;
                *)         echo "warn:Unrecognised OS - Linux scripts may not work here." ;;
            esac ;;
        windows)
            case $PLATFORM in
                gitbash|wsl) if [[ -n $PS_BIN ]]; then echo ok; else echo "no:PowerShell (powershell.exe) was not found in PATH."; fi ;;
                *)           if [[ -n $PS_BIN ]]; then echo "warn:This is $PLAT_LABEL. PowerShell is installed but most of these scripts use Windows-only cmdlets (CIM, Event Log...)."
                             else echo "no:Windows scripts need Windows PowerShell. You can still read their source and notes here."; fi ;;
            esac ;;
    esac
}

# ------------------------------------------------------------------ drawing + menus
FRAME=""
out() { FRAME+="$*${EL}"$'\n'; }
banner_frame() {
    local who="${USER:-${USERNAME:-user}}@$(hostname 2>/dev/null || echo host)" priv
    if host_privileged; then priv="${C_GRN}admin/root${C_RST}"; else priv="${C_DIM}standard user${C_RST}"; fi
    out " ${C_B}${C_CYN}SysAdmin Toolkit${C_RST} ${C_DIM}v$VERSION${C_RST}  ${C_DIM}${G_DOT}${C_RST}  ${PLAT_LABEL}  ${C_DIM}${G_DOT}${C_RST}  ${who}  ${C_DIM}${G_DOT}${C_RST}  ${priv}"
    local r=$ROOT; (( ${#r} > COLS - 10 )) && r="...${r: -$((COLS - 14))}"
    out " ${C_DIM}repo: ${r}${C_RST}"
    out " ${C_DIM}$(hr)${C_RST}"
}

PK_TITLE=""; PK_SUB=""; PK_INFO=""; PK_LABELS=(); PK_HINTS=(); PK_SEL=0; PK_RESULT=-1; PK_FILTER=""; PK_VIS=()
pk_build_vis() {
    PK_VIS=(); local i hay n=${#PK_LABELS[@]}
    for (( i=0; i<n; i++ )); do
        if [[ -z $PK_FILTER ]]; then PK_VIS+=("$i"); continue; fi
        hay="${PK_LABELS[i]} ${PK_HINTS[i]-}"
        [[ ${hay,,} == *"${PK_FILTER,,}"* ]] && PK_VIS+=("$i")
    done
}
info_lines() { [[ -z $PK_INFO ]] && { echo 0; return; }; local t=${PK_INFO//[!$'\n']/}; echo $(( ${#t} + 1 )); }

pick_plain() {
    local k ans count
    PK_FILTER=""
    while true; do
        pk_build_vis; count=${#PK_VIS[@]}
        FRAME=""; term_size; banner_frame; out ""; out " $PK_TITLE"; [[ -n $PK_SUB ]] && out " $PK_SUB"
        [[ -n $PK_INFO ]] && { local l; while IFS= read -r l; do out " $l"; done <<<"$PK_INFO"; }
        out ""; printf '%s' "$FRAME"
        for (( k=0; k<count; k++ )); do
            printf ' %3d) %s' "$((k+1))" "${PK_LABELS[PK_VIS[k]]}"
            [[ -n ${PK_HINTS[PK_VIS[k]]-} ]] && printf '   %s%s%s' "$C_DIM" "${PK_HINTS[PK_VIS[k]]}" "$C_RST"
            printf '\n'
        done
        (( count == 0 )) && echo "   (nothing matches '$PK_FILTER')"
        printf '\n [number]  /text = filter  b = back  Q = quit > '
        read -r ans || { PK_RESULT=-1; return; }
        case $ans in
            b|B|q|back) PK_RESULT=-1; return ;;
            Q) exit 0 ;;
            /*) PK_FILTER=${ans#/} ;;
            ''|*[!0-9]*) ;;
            *) if (( ans >= 1 && ans <= count )); then PK_RESULT=${PK_VIS[ans-1]}; PK_SEL=$PK_RESULT; return; fi ;;
        esac
    done
}

pick() {
    PK_RESULT=-1; PK_FILTER=""
    local n=${#PK_LABELS[@]}
    (( n > 0 )) || return 0
    (( ANSI )) || { pick_plain; return; }
    local pos=0 top=0 i count avail maxl k idx row lab hnt pre room hroom key seq numbered il
    pk_build_vis
    for (( i=0; i<${#PK_VIS[@]}; i++ )); do [[ ${PK_VIS[i]} == "$PK_SEL" ]] && pos=$i; done
    printf '\e[?25l'
    while true; do
        count=${#PK_VIS[@]}
        (( pos >= count )) && pos=$(( count > 0 ? count - 1 : 0 ))
        term_size; il=$(info_lines)
        avail=$(( ROWS - 10 - il )); (( avail < 3 )) && avail=3
        (( pos < top )) && top=$pos
        (( pos >= top + avail )) && top=$(( pos - avail + 1 ))
        (( top < 0 )) && top=0
        numbered=0; (( n <= 9 && ${#PK_FILTER} == 0 )) && numbered=1
        maxl=0
        for (( k=0; k<count; k++ )); do (( ${#PK_LABELS[PK_VIS[k]]} > maxl )) && maxl=${#PK_LABELS[PK_VIS[k]]}; done
        (( maxl > COLS * 55 / 100 )) && maxl=$(( COLS * 55 / 100 ))

        FRAME=""; banner_frame
        out ""; out " ${C_B}${PK_TITLE}${C_RST}"; out " ${C_DIM}${PK_SUB}${C_RST}"
        if [[ -n $PK_INFO ]]; then local l; while IFS= read -r l; do out " $l"; done <<<"$PK_INFO"; fi
        out ""
        if (( count == 0 )); then out "   ${C_DIM}nothing matches '${PK_FILTER}'  (press / then Enter to clear)${C_RST}"; fi
        for (( row=0; row<avail && top+row<count; row++ )); do
            k=$(( top + row )); idx=${PK_VIS[k]}
            pre=""; (( numbered )) && pre="$((k+1)). "
            room=$(( COLS - 6 - ${#pre} ))
            lab=${PK_LABELS[idx]}; hnt=${PK_HINTS[idx]-}
            if [[ -n $hnt ]]; then
                lab=${lab:0:maxl}; printf -v lab '%-*s' "$maxl" "$lab"
                hroom=$(( room - maxl - 2 )); (( hroom < 0 )) && hroom=0; hnt=${hnt:0:hroom}
            else
                lab=${lab:0:room}
            fi
            if (( k == pos )); then
                local plain="${pre}${lab}${hnt:+  $hnt}"; printf -v plain '%-*s' "$(( COLS - 5 ))" "$plain"
                out " ${C_REV}${C_B} ${G_SEL} ${plain:0:$((COLS-5))}${C_RST}"
            else
                out "    ${C_DIM}${pre}${C_RST}${lab}${hnt:+  ${C_DIM}${hnt}${C_RST}}"
            fi
        done
        local more=""; (( count > avail )) && more="  [$((pos+1))/$count]"
        [[ -n $PK_FILTER ]] && more+="  filter: '$PK_FILTER'"
        out ""
        out " ${C_DIM}${G_UP} move   Enter select   / filter   q back   Q quit${more}${C_RST}"
        printf '\e[H%s\e[J' "$FRAME"

        IFS= read -rsn1 key || { PK_RESULT=-1; printf '\e[?25h'; return; }
        if [[ $key == $'\e' ]]; then
            seq=""; IFS= read -rsn2 -t 0.05 seq
            case $seq in
                '[A'|'OA') key=UP ;;   '[B'|'OB') key=DOWN ;;
                '[C'|'OC') key=ENTER ;; '[D'|'OD') key=BACK ;;
                '[H'|'OH') key=HOME ;; '[F'|'OF') key=END ;;
                '[1'|'[7') IFS= read -rsn1 -t 0.05 _; key=HOME ;;
                '[4'|'[8') IFS= read -rsn1 -t 0.05 _; key=END ;;
                '[5') IFS= read -rsn1 -t 0.05 _; key=PGUP ;;
                '[6') IFS= read -rsn1 -t 0.05 _; key=PGDN ;;
                '') key=BACK ;;
                *) key=NONE ;;
            esac
        elif [[ -z $key ]]; then key=ENTER
        fi
        case $key in
            UP|k)   (( pos > 0 )) && pos=$((pos-1)) ;;
            DOWN|j) (( pos < count-1 )) && pos=$((pos+1)) ;;
            PGUP)   pos=$(( pos - avail )); (( pos < 0 )) && pos=0 ;;
            PGDN)   pos=$(( pos + avail )); (( pos > count-1 )) && pos=$((count-1)) ;;
            HOME|g) pos=0 ;;
            END|G)  pos=$(( count > 0 ? count - 1 : 0 )) ;;
            ENTER|l) if (( count > 0 )); then PK_RESULT=${PK_VIS[pos]}; PK_SEL=$PK_RESULT; printf '\e[?25h'; return; fi ;;
            BACK|q|h) if [[ -n $PK_FILTER && $key == BACK ]]; then PK_FILTER=""; pk_build_vis; pos=0
                      else PK_RESULT=-1; printf '\e[?25h'; return; fi ;;
            Q) exit 0 ;;
            /) printf '\e[%d;1H\e[K\e[?25h' "$ROWS"
               read -e -r -p " filter: " -i "$PK_FILTER" PK_FILTER; printf '\e[?25l'
               pk_build_vis; pos=0; top=0 ;;
            [1-9]) if (( numbered && key <= count )); then PK_RESULT=${PK_VIS[key-1]}; PK_SEL=$PK_RESULT; printf '\e[?25h'; return; fi ;;
        esac
    done
}

# ------------------------------------------------------------------ viewing files
declare -A TITLE_CACHE
doc_title() {  # path -> first markdown heading, else file name
    local f=$1 line c=0 t=""
    [[ -n ${TITLE_CACHE[$f]-} ]] && { printf '%s' "${TITLE_CACHE[$f]}"; return; }
    if [[ $f == *.md ]]; then
        while IFS= read -r line && (( c++ < 20 )); do
            line=${line%$'\r'}
            if [[ $line =~ ^#[[:space:]]+(.*)$ ]]; then t=${BASH_REMATCH[1]}; break; fi
        done < "$f"
        t=${t#"${t%%[[:alnum:]]*}"}          # drop leading emoji/symbols
    fi
    [[ -z $t ]] && t=${f##*/}
    TITLE_CACHE[$f]=$t; printf '%s' "$t"
}

render_md() {  # light markdown colouring for the terminal
    awk -v H="$C_B$C_CYN" -v R="$C_RST" -v D="$C_DIM" -v Y="$C_YEL" -v G="$C_GRN" '
        function inl(s,   n,a,i,o) { n=split(s,a,"`"); if (n%2==0) return s; o=""
            for (i=1;i<=n;i++) o = o ((i%2)?a[i]:(Y a[i] R)); return o }
        { sub(/\r$/,"") }
        /^```/ { f=!f; print D $0 R; next }
        f { print G $0 R; next }
        /^<\/?[a-zA-Z][^>]*>$/ { next }
        /^!\[/ { next }
        /^#/ { print "\n" H $0 R; next }
        /^>/ { print D $0 R; next }
        /^[-*] / { sub(/^[-*] /,"  • "); print inl($0); next }
        { print inl($0) }' "$1"
}
pager_stdin() { if [[ -t 1 ]] && have less; then less -R; elif [[ -t 1 ]] && have more; then more; else cat; fi; }
view_file() {  # path [line]
    local f=$1 line=${2:-}
    [[ -r $f ]] || { echo "Cannot read $f"; pause; return; }
    if [[ -t 1 ]] && have less; then
        if [[ $f == *.md && -z $line ]]; then render_md "$f" | less -R
        elif [[ -n $line ]]; then less -R -N +"${line}g" -- "$f"
        else less -R -N -- "$f"; fi
    else
        if [[ $f == *.md ]]; then render_md "$f" | pager_stdin; else pager_stdin < "$f"; fi
    fi
}

browse_files() {  # title files...
    local title=$1; shift
    local -a files=("$@"); local sel=0 f
    while true; do
        PK_LABELS=(); PK_HINTS=()
        for f in "${files[@]}"; do PK_LABELS+=("$(doc_title "$f")"); PK_HINTS+=("${f#"$ROOT"/}"); done
        PK_TITLE=$title; PK_SUB="Enter = read it, q = back"; PK_INFO=""; PK_SEL=$sel
        pick; sel=$PK_SEL
        (( PK_RESULT < 0 )) && return
        view_file "${files[PK_RESULT]}"
    done
}

# ------------------------------------------------------------------ running scripts
L_ARGV=(); L_ENV=(); L_PSFRAG=""; L_SAFE=0; L_ASSUME=0; CMD=(); LAST_LOG=""

ps_path() {  # Git Bash: turn /c/Users/x into C:\Users\x when it exists
    local v=$1
    if [[ $PLATFORM == gitbash && $v == /* && -e $v ]]; then cygpath -w -- "$v"; else printf '%s' "$v"; fi
}

collect_args() {  # idx -> fills L_* ; returns 1 if cancelled
    local idx=$1 os=${SC_OS[$1]} spec type flag label def req safe v j t rc
    L_ARGV=(); L_ENV=(); L_PSFRAG=""; L_SAFE=0
    local -a specs=("${M_SPECS[@]}")
    if (( ${#specs[@]} == 0 )); then
        (( M_UNKNOWN )) || return 0
        specs=('r||Arguments (optional)||0')
    fi
    printf '\n  %sEnter keeps the value shown. Type ! to cancel.%s\n\n' "$C_DIM" "$C_RST"
    for spec in "${specs[@]}"; do
        IFS='|' read -r type flag label def req safe <<<"$spec"
        if [[ $type == s ]]; then
            ask_yn "$label" "$def"; rc=$?
            (( rc == 2 )) && return 1
            if (( rc == 0 )); then
                [[ $os == windows ]] && L_PSFRAG+=" $flag" || L_ARGV+=("$flag")
                [[ $safe == on ]] && L_SAFE=1
            else
                [[ $safe == off ]] && L_SAFE=1
            fi
            echo; continue
        fi
        while true; do
            ask "$label" "$def" || return 1
            v=$ANSWER
            if [[ -z $v && $req == 1 ]]; then echo "  ${C_YEL}This one is required.${C_RST}"; continue; fi
            break
        done
        echo
        case $type in
            p) [[ -z $v && $req != 2 ]] && continue
               if [[ $os == windows ]]; then v=$(ps_path "$v"); L_PSFRAG+=" ${flag:+$flag }'$(psq "$v")'"; else L_ARGV+=("$v"); fi ;;
            l) [[ -z $v ]] && continue
               tokenize "${v//,/ }"; j=""
               for t in "${TOKENS[@]}"; do j+="${j:+,}'$(psq "$t")'"; done
               L_PSFRAG+=" ${flag} $j" ;;
            r) [[ -z $v ]] && continue
               tokenize "$v"
               if [[ $os == windows ]]; then
                   j=""; for t in "${TOKENS[@]}"; do j+="${j:+,}'$(psq "$t")'"; done
                   L_PSFRAG+=" ${flag:+$flag }${flag:+$j}"
                   [[ -z $flag ]] && { L_PSFRAG+=" ${j//,/ }"; }
               else L_ARGV+=("${TOKENS[@]}"); fi ;;
            b) [[ -z $v ]] && continue; L_PSFRAG+=" ${flag} { $v }" ;;
            e) [[ -n $v ]] && L_ENV+=("$flag=$v") ;;
        esac
    done
    return 0
}

collect_custom_args() {  # idx : the user types the arguments themselves
    local idx=$1 os=${SC_OS[$1]} t
    L_ARGV=(); L_ENV=(); L_PSFRAG=""; L_SAFE=0
    local hint=${SC_USAGE[$idx]}
    printf '\n'
    if [[ $os == windows ]]; then
        ask "Arguments, PowerShell syntax (e.g. -Path 'C:\\Data' -WhatIf). Empty = none" "" "Example: ${hint}" || return 1
        L_PSFRAG=" $ANSWER"
    else
        ask "Arguments, as you would type them after the script name. Empty = none" "" "Usage: ${hint}" || return 1
        tokenize "$ANSWER"; L_ARGV=("${TOKENS[@]}")
    fi
    return 0
}

record_history() {  # idx
    local idx=$1 rel=${SC_PATH[$1]#"$ROOT"/} packed="" a
    if [[ ${SC_OS[idx]} == windows ]]; then packed=$L_PSFRAG
    else for a in "${L_ARGV[@]}"; do packed+="${packed:+$'\x1f'}$a"; done; fi
    printf '%s\t%s\t%s\t%s\n' "$(date +%s)" "${SC_OS[idx]}" "$rel" "$packed" >> "$HIST_FILE" 2>/dev/null
    if [[ -f $HIST_FILE ]] && (( $(wc -l < "$HIST_FILE") > 200 )); then
        tail -n 100 "$HIST_FILE" > "$HIST_FILE.tmp" && mv "$HIST_FILE.tmp" "$HIST_FILE"
    fi
}

make_wrapper() {
    local dir="" t
    if [[ $PLATFORM == wsl ]]; then
        t=$(cmd.exe /c 'echo %TEMP%' 2>/dev/null | tr -d '\r'); [[ -n $t ]] && dir=$(wslpath -u "$t" 2>/dev/null)
    fi
    [[ -d $dir ]] || dir=${TMPDIR:-/tmp}
    WRAPPER=$(mktemp "$dir/tk-run-XXXXXX") || return 1
    mv "$WRAPPER" "$WRAPPER.ps1" && WRAPPER="$WRAPPER.ps1"
}

# launch IDX   (arguments already in L_*)
launch() {
    local idx=$1 os=${SC_OS[$1]} path=${SC_PATH[$1]} name=${SC_NAME[$1]} rel sup use_sudo=0 rc t0 preview wp
    rel=${path#"$ROOT"/}
    sup=$(run_support "$os")
    case $sup in
        no:*)   echo; echo "  ${C_RED}Cannot run here:${C_RST} ${sup#no:}"; pause; return 1 ;;
        warn:*) echo; echo "  ${C_YEL}Heads-up:${C_RST} ${sup#warn:}"
                (( L_ASSUME )) || confirm "Try anyway?" n || return 1 ;;
    esac

    # privileges
    if [[ $os == windows ]]; then
        if (( M_ROOT > 0 )) && [[ $PLATFORM == gitbash || $PLATFORM == wsl ]] && ! win_admin; then
            echo "  ${C_YEL}This script needs an elevated (Administrator) session.${C_RST}"
            echo "  Close this window, open the terminal as Administrator, run ./toolkit.sh again."
            (( L_ASSUME )) || confirm "Run it anyway (it will probably refuse)?" n || return 1
        fi
    elif (( M_ROOT > 0 && EUID != 0 )) && [[ $PLATFORM != gitbash ]]; then
        if have sudo && (( ! L_ASSUME )); then
            local why="needs root"; (( M_ROOT == 2 )) && why="shows more with root"
            confirm "This script $why. Run it with sudo?" y && use_sudo=1
        elif (( M_ROOT == 1 )) && (( ! L_ASSUME )); then
            echo "  ${C_YEL}Needs root and sudo is not available.${C_RST}"; confirm "Run anyway?" n || return 1
        fi
    fi

    # build the command
    CMD=()
    if [[ $os == windows ]]; then
        make_wrapper || { echo "  could not create a temp file"; return 1; }
        wp=$(to_win "$path")
        { printf '\xef\xbb\xbf'
          printf '$ErrorActionPreference = "Continue"\n'
          printf "& '%s'%s\n" "$(psq "$wp")" "$L_PSFRAG"
          printf 'if ($null -ne $LASTEXITCODE) { exit $LASTEXITCODE } elseif (-not $?) { exit 1 } else { exit 0 }\n'
        } > "$WRAPPER"
        CMD=("$PS_BIN" -NoProfile)
        [[ $PS_BIN != pwsh ]] && CMD+=(-ExecutionPolicy Bypass)
        CMD+=(-File "$(to_win "$WRAPPER")")
        preview=".\\${rel//\//\\}${L_PSFRAG}"
    elif [[ $PLATFORM == gitbash ]]; then            # Linux script from Git Bash -> through WSL
        local lp; lp=$(wsl.exe wslpath -a "$(cygpath -w "$path")" 2>/dev/null | tr -d '\r')
        CMD=(env MSYS2_ARG_CONV_EXCL='*' wsl.exe -e)
        (( ${#L_ENV[@]} )) && CMD+=(env "${L_ENV[@]}")
        CMD+=(bash "$lp" "${L_ARGV[@]}")
        printf -v preview '%q ' wsl bash "$rel" "${L_ARGV[@]}"
    else
        CMD=(bash "$path" "${L_ARGV[@]}")
        (( ${#L_ENV[@]} )) && CMD=(env "${L_ENV[@]}" "${CMD[@]}")
        (( use_sudo )) && CMD=(sudo "${CMD[@]}")
        local shown=(bash "$rel" "${L_ARGV[@]}"); (( ${#L_ENV[@]} )) && shown=(env "${L_ENV[@]/=*/=...}" "${shown[@]}")
        (( use_sudo )) && shown=(sudo "${shown[@]}")
        printf -v preview '%q ' "${shown[@]}"
    fi

    # preview + confirmation
    if (( ! L_ASSUME )); then
        echo; echo "  ${C_B}About to run:${C_RST} ${preview}"
        (( M_LONG )) && echo "  ${C_DIM}This keeps running until you press Ctrl+C (you will come back to the menu).${C_RST}"
        if (( L_SAFE )); then
            echo "  ${C_GRN}Preview/dry-run mode: nothing will be changed.${C_RST}"
            confirm "Run it?" y || return 1
        else
            case $M_RISK in
                R) confirm "Run it? (read-only)" y || return 1 ;;
                D) echo "  ${C_RED}This can delete or overwrite data and may be hard to undo.${C_RST}"
                   confirm_typed "Really run it?" || return 1 ;;
                *) echo "  ${C_YEL}This changes the system.${C_RST}"
                   confirm "Run it?" n || return 1 ;;
            esac
        fi
        record_history "$idx"
    fi

    # go
    (( ! L_ASSUME )) && { echo; echo "  ${C_DIM}$(hr)${C_RST}"; }
    t0=$SECONDS
    trap ':' INT
    if (( LOG_RUNS && ! L_ASSUME )); then
        mkdir -p "$LOG_DIR"; LAST_LOG="$LOG_DIR/$(date +%Y%m%d-%H%M%S)-${name}.log"
        "${CMD[@]}" 2>&1 | tee "$LAST_LOG"; rc=${PIPESTATUS[0]}
    else
        LAST_LOG=""; "${CMD[@]}"; rc=$?
    fi
    trap on_int INT
    [[ -n $WRAPPER ]] && { rm -f -- "$WRAPPER"; WRAPPER=""; }
    if (( ! L_ASSUME )); then
        echo "  ${C_DIM}$(hr)${C_RST}"
        if (( rc == 0 )); then echo "  ${C_GRN}Finished OK${C_RST} in $((SECONDS - t0))s"
        elif (( rc == 130 )); then echo "  ${C_YEL}Stopped (Ctrl+C)${C_RST} after $((SECONDS - t0))s"
        else echo "  ${C_RED}Exited with code $rc${C_RST} after $((SECONDS - t0))s"; fi
        [[ -n $LAST_LOG ]] && echo "  Output saved to: $LAST_LOG"
        pause
    fi
    return $rc
}

run_guided() {  # idx
    curate "${SC_NAME[$1]}"
    collect_args "$1" || { echo "  cancelled"; return 1; }
    launch "$1"
}
run_custom() {
    curate "${SC_NAME[$1]}"
    collect_custom_args "$1" || { echo "  cancelled"; return 1; }
    launch "$1"
}

# ------------------------------------------------------------------ screens
script_screen() {  # idx
    local idx=$1 sel=0 os=${SC_OS[$1]} sup lab sup_txt run_txt topic
    while true; do
        curate "${SC_NAME[idx]}"
        sup=$(run_support "$os")
        case $sup in ok) sup_txt="${C_GRN}yes${C_RST}" ;; warn:*) sup_txt="${C_YEL}maybe${C_RST}  ${sup#warn:}" ;; no:*) sup_txt="${C_RED}no${C_RST}  ${sup#no:}" ;; esac
        local rt="none"
        case $M_ROOT in 1) rt="${C_YEL}root/admin required${C_RST}" ;; 2) rt="root/admin recommended" ;; esac
        [[ $os == linux ]] && lab="Linux" || lab="Windows"
        term_size; local w=$(( COLS - 14 ))
        PK_INFO="${C_B}${SC_NAME[idx]}${C_RST}  ${C_DIM}${lab} ${G_DOT} $(pretty_topic "${SC_TOPIC[idx]}")${C_RST}"
        PK_INFO+=$'\n'"${SC_DESC[idx]:0:$((COLS-4))}"
        [[ -n ${SC_USAGE[idx]} ]] && PK_INFO+=$'\n'"${C_DIM}Usage:${C_RST} ${SC_USAGE[idx]:0:$w}"
        PK_INFO+=$'\n'"${C_DIM}Safety:${C_RST} $(risk_label)   ${C_DIM}Privileges:${C_RST} ${rt}"
        PK_INFO+=$'\n'"${C_DIM}Runs on this machine:${C_RST} ${sup_txt:0:$((COLS+30))}"
        PK_TITLE="What would you like to do?"; PK_SUB=""
        PK_LABELS=("Run it - I'll ask for each option" "Run it with arguments I type myself" "Read the source code" "Read this topic's notes" "Back")
        PK_HINTS=("recommended" "" "" "" ""); PK_SEL=$sel
        pick; sel=$PK_SEL
        case $PK_RESULT in
            0) run_guided "$idx" ;;
            1) run_custom "$idx" ;;
            2) view_file "${SC_PATH[idx]}" ;;
            3) [[ -f ${SC_DIR[idx]}/README.md ]] && view_file "${SC_DIR[idx]}/README.md" || { echo "no notes for this topic"; pause; } ;;
            *) return ;;
        esac
    done
}

cfg_hint() {  # basename -> where it normally goes
    case $1 in
        99-hardening.conf)        echo "Goes in /etc/sysctl.d/99-hardening.conf, then: sudo sysctl --system" ;;
        myapp.service|backup.service) echo "Goes in /etc/systemd/system/, then: sudo systemctl daemon-reload" ;;
        backup.timer)             echo "Goes in /etc/systemd/system/, then: sudo systemctl enable --now backup.timer" ;;
        sshd_config.hardened)     echo "Suggestions for /etc/ssh/sshd_config. Test with 'sudo sshd -t' and keep a session open!" ;;
        ssh_config.example)       echo "Merge into ~/.ssh/config" ;;
        crontab.example)          echo "Install with: crontab -e   (paste the lines you need)" ;;
        inventory.ini)            echo "Ansible inventory: ansible-playbook -i inventory.ini playbook-webserver.yml" ;;
        playbook-webserver.yml)   echo "Run with: ansible-playbook -i inventory.ini playbook-webserver.yml --check" ;;
        logrotate-myapp.conf)     echo "Goes in /etc/logrotate.d/myapp  (test: sudo logrotate -d /etc/logrotate.d/myapp)" ;;
        nginx-site.conf)          echo "Goes in /etc/nginx/sites-available/, symlink to sites-enabled/, then: sudo nginx -t" ;;
        docker-compose.example.yml) echo "Copy as docker-compose.yml, then: docker compose up -d" ;;
        Dockerfile.example)       echo "Copy as Dockerfile, then: docker build -t myapp ." ;;
        script-template.*)        echo "Starting point for your own scripts - copy it and rename it." ;;
        *)                        echo "Example/config file - review before using." ;;
    esac
}

config_screen() {  # path
    local f=$1 sel=0 dest d
    while true; do
        PK_INFO="${C_B}${f##*/}${C_RST}  ${C_DIM}${f#"$ROOT"/}${C_RST}"$'\n'"$(cfg_hint "${f##*/}")"
        PK_TITLE="What would you like to do?"; PK_SUB=""
        PK_LABELS=("View the file" "Copy it into the current folder  ($PWD)" "Copy it to another folder..." "Back"); PK_HINTS=(); PK_SEL=$sel
        pick; sel=$PK_SEL
        case $PK_RESULT in
            0) view_file "$f" ;;
            1|2)
                d=$PWD
                if (( PK_RESULT == 2 )); then ask "Destination folder" "$HOME" || continue; d=${ANSWER/#\~/$HOME}; fi
                [[ -d $d ]] || { echo "  $d is not a folder"; pause; continue; }
                dest="$d/${f##*/}"
                if [[ -e $dest ]] && ! confirm "$dest exists. Overwrite?" n; then continue; fi
                cp -- "$f" "$dest" && echo "  ${C_GRN}Copied to $dest${C_RST}"; pause ;;
            *) return ;;
        esac
    done
}

configs_menu() {
    local sel=0 i
    while true; do
        PK_LABELS=(); PK_HINTS=()
        for (( i=0; i<${#CF_PATH[@]}; i++ )); do PK_LABELS+=("${G_CFG} ${CF_PATH[i]##*/}"); PK_HINTS+=("${CF_TOPIC[i]}"); done
        PK_TITLE="Config + example files"; PK_SUB="systemd units, nginx, sshd, sysctl, cron, ansible, docker, script templates. Enter = open"
        PK_INFO=""; PK_SEL=$sel
        pick; sel=$PK_SEL
        (( PK_RESULT < 0 )) && return
        config_screen "${CF_PATH[PK_RESULT]}"
    done
}

category_menu() {  # os dir
    local os=$1 dir=$2 sel=0 i f
    local -a kind ref
    while true; do
        PK_LABELS=(); PK_HINTS=(); kind=(); ref=()
        for (( i=0; i<${#SC_PATH[@]}; i++ )); do
            [[ ${SC_DIR[i]} == "$dir" ]] || continue
            curate "${SC_NAME[i]}"
            PK_LABELS+=("${G_RUN} ${SC_NAME[i]}"); PK_HINTS+=("[$(risk_tag "$M_RISK")] ${SC_DESC[i]}"); kind+=(S); ref+=("$i")
        done
        for (( i=0; i<${#CF_PATH[@]}; i++ )); do
            [[ ${CF_PATH[i]%/scripts/*} == "$dir" ]] || continue
            PK_LABELS+=("${G_CFG} ${CF_PATH[i]##*/}"); PK_HINTS+=("config/example file"); kind+=(C); ref+=("${CF_PATH[i]}")
        done
        for f in "$dir"/*.md; do
            [[ ${f##*/} == README.md ]] && continue
            PK_LABELS+=("${G_DOC} $(doc_title "$f")"); PK_HINTS+=("guide"); kind+=(G); ref+=("$f")
        done
        [[ -f $dir/README.md ]] && { PK_LABELS+=("${G_DOC} Notes for this topic (README)"); PK_HINTS+=("commands, explanations, gotchas"); kind+=(G); ref+=("$dir/README.md"); }
        PK_TITLE="$( [[ $os == linux ]] && echo Linux || echo Windows ) ${G_DOT} $(pretty_topic "${dir##*/}")"
        PK_SUB="[R] read-only  [C] changes system  [D] destructive   Enter = open"; PK_INFO=""; PK_SEL=$sel
        pick; sel=$PK_SEL
        (( PK_RESULT < 0 )) && return
        case ${kind[PK_RESULT]} in
            S) script_screen "${ref[PK_RESULT]}" ;;
            C) config_screen "${ref[PK_RESULT]}" ;;
            G) view_file "${ref[PK_RESULT]}" ;;
        esac
    done
}

os_menu() {  # os
    local os=$1 sel=0 d n i
    local -a dirs
    while true; do
        PK_LABELS=(); PK_HINTS=(); dirs=()
        for d in "$ROOT/$os"/*/; do
            d=${d%/}; dirs+=("$d")
            n=0; for (( i=0; i<${#SC_DIR[@]}; i++ )); do [[ ${SC_DIR[i]} == "$d" ]] && n=$((n+1)); done
            PK_LABELS+=("$(pretty_topic "${d##*/}")"); PK_HINTS+=("$n script$([[ $n != 1 ]] && echo s)")
        done
        if [[ $os == linux ]]; then PK_TITLE="Linux scripts (bash)"; else PK_TITLE="Windows scripts (PowerShell)"; fi
        local sup; sup=$(run_support "$os")
        case $sup in ok) PK_SUB="Runs on this machine: yes" ;; warn:*) PK_SUB="${C_YEL}${sup#warn:}${C_RST}" ;; no:*) PK_SUB="${C_RED}${sup#no:}${C_RST}" ;; esac
        PK_INFO=""; PK_SEL=$sel
        pick; sel=$PK_SEL
        (( PK_RESULT < 0 )) && return
        category_menu "$os" "${dirs[PK_RESULT]}"
    done
}

all_scripts_menu() {
    local sel=0 i
    while true; do
        PK_LABELS=(); PK_HINTS=()
        for (( i=0; i<${#SC_NAME[@]}; i++ )); do
            curate "${SC_NAME[i]}"
            PK_LABELS+=("[$([[ ${SC_OS[i]} == linux ]] && echo L || echo W)] ${SC_NAME[i]}")
            PK_HINTS+=("[$(risk_tag "$M_RISK")] ${SC_DESC[i]}")
        done
        PK_TITLE="Every script (${#SC_NAME[@]})"; PK_SUB="Press / and type to filter, e.g. 'backup', 'disk', 'user', 'port'.   [L]inux [W]indows"
        PK_INFO=""; PK_SEL=$sel
        pick; sel=$PK_SEL
        (( PK_RESULT < 0 )) && return
        script_screen "$PK_RESULT"
    done
}

library_menu() {
    local sel=0
    local -a f
    while true; do
        PK_LABELS=("Start here: the main README" "Linux topic notes" "Windows topic notes" "Troubleshooting guides" "Hands-on labs" "Cheat sheets" "Docs, style guide, templates")
        PK_HINTS=("" "14 topics" "12 topics" "symptom -> evidence -> cause -> fix" "break/fix + build exercises" "commands, ports, git, win vs linux" "learning path, contributing, incident template")
        PK_TITLE="Library: read the notes"; PK_SUB=""; PK_INFO=""; PK_SEL=$sel
        pick; sel=$PK_SEL
        case $PK_RESULT in
            0) view_file "$ROOT/README.md" ;;
            1) f=("$ROOT/linux/README.md" "$ROOT"/linux/*/README.md); browse_files "Linux topic notes" "${f[@]}" ;;
            2) f=("$ROOT/windows/README.md" "$ROOT"/windows/*/README.md); browse_files "Windows topic notes" "${f[@]}" ;;
            3) f=("$ROOT"/linux/*troubleshooting/*.md "$ROOT"/windows/*troubleshooting/README.md); browse_files "Troubleshooting guides" "${f[@]}" ;;
            4) f=("$ROOT"/labs/*.md); browse_files "Hands-on labs" "${f[@]}" ;;
            5) f=("$ROOT"/cheatsheets/*.md); browse_files "Cheat sheets" "${f[@]}" ;;
            6) f=("$ROOT"/docs/*.md "$ROOT/CONTRIBUTING.md" "$ROOT/LICENSE"); browse_files "Docs" "${f[@]}" ;;
            *) return ;;
        esac
    done
}

search_repo() {
    local term sel=0 line rel ln txt
    while true; do
        clear_screen
        FRAME=""; banner_frame; printf '%s\n' "$FRAME"
        ask "Search every note, script and config for (case-insensitive text; empty = back)" "" "Examples: 'inode', 'fail2ban', 'robocopy', 'ssh-keygen'" || return
        term=$ANSWER; [[ -z $term ]] && return
        local -a hits=(); local -a labs=(); local -a lns=(); local -a hs=()
        while IFS= read -r line; do
            rel=${line%%:*}; line=${line#*:}; ln=${line%%:*}; txt=${line#*:}
            hits+=("$ROOT/$rel"); lns+=("$ln"); labs+=("$rel:$ln"); hs+=("$(trim "$txt")")
        done < <(cd "$ROOT" && grep -rIniF --exclude-dir=.git --exclude=toolkit.sh -- "$term" . 2>/dev/null | sed 's#^\./##' | head -300)
        if (( ${#hits[@]} == 0 )); then echo "  Nothing found for '$term'."; pause; continue; fi
        sel=0
        while true; do
            PK_LABELS=("${labs[@]}"); PK_HINTS=("${hs[@]}")
            PK_TITLE="${#hits[@]} match(es) for '$term'$( (( ${#hits[@]} == 300 )) && echo ' (first 300)')"; PK_SUB="Enter = open the file at that line"
            PK_INFO=""; PK_SEL=$sel
            pick; sel=$PK_SEL
            (( PK_RESULT < 0 )) && break
            view_file "${hits[PK_RESULT]}" "${lns[PK_RESULT]}"
        done
    done
}

quick_snapshot() {
    local a b
    a=$(find_script system-info "$HOST_FAMILY") && b=$(find_script health-check "$HOST_FAMILY")
    [[ -n $a && -n $b ]] || { echo "  snapshot scripts not found"; pause; return; }
    clear_screen
    echo "  ${C_B}Quick snapshot: system info + health check${C_RST}"
    L_ASSUME=1
    local i
    for i in "$a" "$b"; do
        curate "${SC_NAME[i]}"; L_ARGV=(); L_ENV=(); L_PSFRAG=""
        echo; echo "  ${C_CYN}== ${SC_NAME[i]} ==${C_RST}"
        launch "$i"
    done
    L_ASSUME=0
    pause
}

history_menu() {
    local sel=0 ts os rel packed i idx s a
    while true; do
        [[ -s $HIST_FILE ]] || { clear_screen; echo "  No runs recorded yet."; pause; return; }
        local -a H_OS=() H_REL=() H_ARGS=(); PK_LABELS=(); PK_HINTS=()
        while IFS=$'\t' read -r ts os rel packed; do
            printf -v s '%(%F %H:%M)T' "$ts"
            H_OS+=("$os"); H_REL+=("$rel"); H_ARGS+=("$packed")
            PK_LABELS+=("$s  ${rel##*/}"); PK_HINTS+=("${packed//$'\x1f'/ }")
        done < <(tail -n 50 "$HIST_FILE" | tac 2>/dev/null || tail -n 50 "$HIST_FILE")
        PK_TITLE="Recent runs"; PK_SUB="Enter = run the same command again (environment variables are never stored)"; PK_INFO=""; PK_SEL=$sel
        pick; sel=$PK_SEL
        (( PK_RESULT < 0 )) && return
        idx=""; for (( i=0; i<${#SC_PATH[@]}; i++ )); do [[ ${SC_PATH[i]} == "$ROOT/${H_REL[PK_RESULT]}" ]] && idx=$i; done
        [[ -z $idx ]] && { echo "  That script no longer exists."; pause; continue; }
        curate "${SC_NAME[idx]}"; L_ARGV=(); L_ENV=(); L_PSFRAG=""; L_SAFE=0
        if [[ ${H_OS[PK_RESULT]} == windows ]]; then L_PSFRAG=${H_ARGS[PK_RESULT]}
        else IFS=$'\x1f' read -r -a L_ARGV <<<"${H_ARGS[PK_RESULT]}"; fi
        launch "$idx"
    done
}

doctor() {
    echo "${C_B}Environment check${C_RST}"
    printf '  %-22s %s\n' "Platform" "$PLAT_LABEL"
    printf '  %-22s %s\n' "bash" "$BASH_VERSION"
    printf '  %-22s %s\n' "Repo" "$ROOT"
    printf '  %-22s %s\n' "State folder" "$STATE_DIR"
    printf '  %-22s %s\n' "PowerShell" "${PS_BIN:-not found}"
    printf '  %-22s %s\n' "sudo" "$(have sudo && echo yes || echo no)"
    printf '  %-22s %s\n' "pager (less)" "$(have less && echo yes || echo 'no - plain output')"
    [[ $PLATFORM == gitbash ]] && printf '  %-22s %s\n' "WSL (for Linux scripts)" "$(have wsl.exe && echo yes || echo no)"
    printf '  %-22s %s\n' "Privileged now" "$(host_privileged && echo yes || echo no)"
    printf '  %-22s %s\n' "Can run Linux scripts" "$(run_support linux)"
    printf '  %-22s %s\n' "Can run Windows scripts" "$(run_support windows)"
    local l=0 w=0 i
    for (( i=0; i<${#SC_OS[@]}; i++ )); do [[ ${SC_OS[i]} == linux ]] && l=$((l+1)) || w=$((w+1)); done
    printf '  %-22s %s\n' "Scripts found" "$l Linux, $w Windows, ${#CF_PATH[@]} config/example files"
}

settings_menu() {
    local sel=0
    while true; do
        PK_LABELS=("Recent runs" "Save script output to log files: $( (( LOG_RUNS )) && echo ON || echo OFF )  (toggle)" "Read saved logs" "Clear run history" "Environment check" "Keyboard help")
        PK_HINTS=("re-run something" "off by default: logs can contain secrets" "$LOG_DIR" "" "what can this machine run?" "")
        PK_TITLE="History and settings"; PK_SUB=""; PK_INFO=""; PK_SEL=$sel
        pick; sel=$PK_SEL
        case $PK_RESULT in
            0) history_menu ;;
            1) LOG_RUNS=$(( 1 - LOG_RUNS )); save_settings ;;
            2) local -a lf=("$LOG_DIR"/*.log); if (( ${#lf[@]} )); then
                   local -a sorted; mapfile -t sorted < <(printf '%s\n' "${lf[@]}" | sort -r); browse_files "Saved logs" "${sorted[@]}"
               else echo "  No logs yet. Turn logging on, run something."; pause; fi ;;
            3) confirm "Delete the run history?" n && { rm -f "$HIST_FILE"; echo "  done"; pause; } ;;
            4) clear_screen; doctor; pause ;;
            5) clear_screen
               cat <<EOF
  ${C_B}Keys${C_RST}
    Up/Down or j/k   move              Enter or Right   open
    PgUp/PgDn        page              Home/End or g/G  first/last
    /                filter the list   (Esc clears the filter)
    q or Left        go back           Q                quit
    1-9              jump (short lists)
  ${C_B}While a script runs${C_RST}
    Ctrl+C stops the script and returns to the menu.
  ${C_B}Tips${C_RST}
    Every script asks for its options; Enter keeps the default shown.
    Dry-run / preview is the default wherever the script supports it.
    './toolkit.sh --run port-check example.com:443' runs without menus.
EOF
               pause ;;
            *) return ;;
        esac
    done
}

main_menu() {
    local sel=0 host_first other
    while true; do
        PK_LABELS=("Linux scripts" "Windows scripts" "Find a script (all, filterable)" "Library: notes, troubleshooting, labs, cheat sheets" "Search the whole repo for text" "Config + example files (systemd, nginx, ssh...)" "Quick snapshot of this machine" "History and settings" "Quit")
        PK_HINTS=("bash, 14 topics" "PowerShell, 12 topics" "${#SC_NAME[@]} scripts" "read everything in the repo" "scripts + notes + configs" "view or copy" "system info + health check" "re-run, logging, help" "")
        [[ $HOST_FAMILY == linux ]] && PK_HINTS[0]+="  <- this machine" || PK_HINTS[1]+="  <- this machine"
        PK_TITLE="What do you need?"; PK_SUB="Pick something, or press / to filter. Nothing runs without showing you the command first."
        PK_INFO=""; PK_SEL=$sel
        pick; sel=$PK_SEL
        case $PK_RESULT in
            0) os_menu linux ;;
            1) os_menu windows ;;
            2) all_scripts_menu ;;
            3) library_menu ;;
            4) search_repo ;;
            5) configs_menu ;;
            6) quick_snapshot ;;
            7) settings_menu ;;
            *) clear_screen; return ;;
        esac
    done
}

# ------------------------------------------------------------------ non-interactive modes
cli_list() {
    local i
    printf '%-8s %-26s %-30s %-5s %s\n' OS TOPIC SCRIPT RISK DESCRIPTION
    for (( i=0; i<${#SC_NAME[@]}; i++ )); do
        [[ -n $CLI_OS && ${SC_OS[i]} != "$CLI_OS" ]] && continue
        curate "${SC_NAME[i]}"
        printf '%-8s %-26s %-30s %-5s %s\n' "${SC_OS[i]}" "${SC_TOPIC[i]}" "${SC_NAME[i]}" "$(risk_tag "$M_RISK")" "${SC_DESC[i]}"
    done
    echo; echo "Risk: R read-only, C changes system, D destructive, ? unknown"
}
cli_run() {
    [[ -n $RUN_NAME ]] || { echo "Usage: toolkit.sh --run NAME [ARGS...]" >&2; exit 2; }
    local os=${CLI_OS:-$HOST_FAMILY} idx t a
    case ${RUN_NAME,,} in *.ps1) os=windows ;; *.sh) os=linux ;; esac
    idx=$(find_script "$RUN_NAME" "$os") || idx=$(find_script "$RUN_NAME" "") || { echo "No script called '$RUN_NAME'. Try --list." >&2; exit 2; }
    curate "${SC_NAME[idx]}"
    L_ARGV=(); L_ENV=(); L_PSFRAG=""; L_SAFE=0; L_ASSUME=1
    if [[ ${SC_OS[idx]} == windows ]]; then
        for a in "${RUN_ARGS[@]}"; do
            if [[ $a =~ ^-[A-Za-z] ]]; then L_PSFRAG+=" $a"; else L_PSFRAG+=" '$(psq "$(ps_path "$a")")'"; fi
        done
    else L_ARGV=("${RUN_ARGS[@]}"); fi
    launch "$idx"; exit $?
}

# ------------------------------------------------------------------ go
case $MODE in
    list)   cli_list; exit 0 ;;
    doctor) doctor; exit 0 ;;
    run)    cli_run ;;
esac

if [[ ! -t 0 ]] && (( ! PLAIN )); then
    echo "toolkit.sh needs an interactive terminal for the menu." >&2
    echo "Non-interactive use: --list, --doctor, or --run NAME [ARGS]." >&2
    exit 1
fi
main_menu
