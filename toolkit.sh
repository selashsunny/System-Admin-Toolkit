#!/usr/bin/env bash
#
# toolkit.sh - Interactive launcher for the SysAdmin Toolkit (Linux + Windows)
#
# Browse notes, read labs and cheat sheets, search the repo, and run scripts
# from one menu. Detects your platform automatically:
#   Linux / WSL          -> runs the Bash scripts in linux/
#   Git Bash / WSL       -> runs the PowerShell scripts in windows/
#
# Usage:  ./toolkit.sh            (Windows: double-click toolkit.bat)
#         ./toolkit.sh --help | --version
#
# Pure Bash, no extra dependencies (uses less/grep/sed/awk if present).

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="1.0.0"
LOG_FILE="${HOME:-.}/.sysadmin-toolkit.log"
CHOICE=0

# ---------- colours ----------
if [[ -t 1 ]]; then
    B=$'\e[1m'; DIM=$'\e[2m'; RED=$'\e[31m'; GRN=$'\e[32m'
    YEL=$'\e[33m'; CYN=$'\e[36m'; RST=$'\e[0m'
else
    B=""; DIM=""; RED=""; GRN=""; YEL=""; CYN=""; RST=""
fi

# ---------- platform detection ----------
PLATFORM="unknown"; PS_BIN=""
detect_platform() {
    case "$(uname -s 2>/dev/null)" in
        Linux*)
            if grep -qiE 'microsoft|wsl' /proc/version 2>/dev/null; then PLATFORM="wsl"; else PLATFORM="linux"; fi ;;
        MINGW*|MSYS*|CYGWIN*) PLATFORM="gitbash" ;;
        Darwin*) PLATFORM="mac" ;;
    esac
    local c list
    case $PLATFORM in
        wsl)     list="pwsh.exe powershell.exe" ;;
        gitbash) list="pwsh powershell pwsh.exe powershell.exe" ;;
        *)       list="" ;;
    esac
    for c in $list; do
        if command -v "$c" >/dev/null 2>&1; then PS_BIN=$c; break; fi
    done
}

platform_label() {
    case $PLATFORM in
        linux)   echo "Linux" ;;
        wsl)     echo "WSL" ;;
        gitbash) echo "Windows (Git Bash)" ;;
        mac)     echo "macOS (browse only)" ;;
        *)       echo "Unknown" ;;
    esac
}

linux_runnable()   { [[ $PLATFORM == linux || $PLATFORM == wsl ]]; }
windows_runnable() { [[ -n $PS_BIN && ( $PLATFORM == gitbash || $PLATFORM == wsl ) ]]; }

can_run() {
    case $1 in
        *.sh)  linux_runnable ;;
        *.ps1) windows_runnable ;;
        *)     return 1 ;;
    esac
}

why_cannot_run() {
    case $1 in
        *.sh)  echo "Bash scripts in linux/ run on Linux or WSL (this is: $(platform_label))." ;;
        *.ps1) echo "PowerShell scripts run on Windows via toolkit.bat (Git Bash), or from WSL (this is: $(platform_label))." ;;
        *)     echo "This is a config/template file - view it, then copy it where it belongs." ;;
    esac
}

winpath() {
    if   command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"
    elif command -v wslpath >/dev/null 2>&1; then wslpath -w "$1"
    else printf '%s' "$1"; fi
}

is_root() { [[ ${EUID:-1} -eq 0 ]]; }

# ---------- UI helpers ----------
banner() {
    clear 2>/dev/null || printf '\n\n'
    printf '%s========================================================================%s\n' "$B$CYN" "$RST"
    printf '%s   SysAdmin Toolkit By Selash Sunny v%s%s\n' "$B$CYN" "$VERSION" "$RST"
    printf '%s========================================================================%s\n' "$B$CYN" "$RST"
    printf ' %sPlatform:%s %s   %sPowerShell:%s %s   %sPrivileged:%s %s\n' \
        "$B" "$RST" "$(platform_label)" "$B" "$RST" "${PS_BIN:-n/a}" "$B" "$RST" "$(is_root && echo yes || echo no)"
}

pause() { printf '\n%sPress Enter to continue...%s' "$DIM" "$RST"; read -r _ || true; }
bye()   { printf '\nGoodbye!\n'; exit 0; }

# pick "Title" item1 item2 ... -> CHOICE = 1..N, 0 = back, -1 = quit
pick() {
    local title=$1; shift
    local n=$# i=1 item ans
    printf '\n%s%s%s\n' "$B" "$title" "$RST"
    for item in "$@"; do
        printf '  %s%2d)%s %s\n' "$YEL" "$i" "$RST" "$item"
        i=$((i + 1))
    done
    printf '  %s b)%s Back    %s q)%s Quit\n' "$YEL" "$RST" "$YEL" "$RST"
    while true; do
        read -rp "> " ans || { CHOICE=-1; return; }
        case $ans in
            b|B|0) CHOICE=0;  return ;;
            q|Q)   CHOICE=-1; return ;;
            ''|*[!0-9]*) echo "Enter a number, b (back) or q (quit)." ;;
            *) if (( ans >= 1 && ans <= n )); then CHOICE=$ans; return; else echo "Choose 1-$n, b or q."; fi ;;
        esac
    done
}

ask_yn() {
    local prompt=$1 def=${2:-n} hint ans
    [[ $def == y ]] && hint='[Y/n]' || hint='[y/N]'
    read -rp "$prompt $hint " ans || return 1
    ans=${ans:-$def}
    [[ $ans == [Yy]* ]]
}

view_file() {
    if command -v less >/dev/null 2>&1; then less -R "$1"
    else cat "$1"; pause; fi
}

pretty_name() {
    local n=${1##*/}
    n=${n#[0-9][0-9]-}; n=${n//-/ }
    printf '%s%s' "$(printf '%s' "${n:0:1}" | tr '[:lower:]' '[:upper:]')" "${n:1}"
}

head_title() {
    local t
    t=$(sed -n '1{s/^# *//;s/^[^A-Za-z0-9]*//;p;q;}' "$1" 2>/dev/null)
    printf '%s' "${t:-${1##*/}}"
}

count_files() {
    local n=0 f
    for f in "$1"/scripts/*; do [[ -f $f ]] && n=$((n + 1)); done
    echo "$n"
}

describe() {
    local f=$1
    case $f in
        *.ps1) awk '/\.SYNOPSIS/ { l=$0; sub(/.*\.SYNOPSIS[ \t]*/,"",l); if (l=="") getline l; sub(/^[ \t]+/,"",l); print l; exit }' "$f" ;;
        *)     sed -n '1{/^#!/d}; /^#/{s/^# *//;p;q;}' "$f" 2>/dev/null | head -1 ;;
    esac
}

show_header() {
    local f=$1
    printf '%s' "$DIM"
    case $f in
        *.sh)  awk 'NR==1 && /^#!/ {next} /^#/ {sub(/^# ?/,""); print; next} {exit}' "$f" | head -20 ;;
        *.ps1) awk '/^<#/ {p=1; next} /^#>/ {exit} p {print}' "$f" | head -20 ;;
        *)     head -12 "$f" ;;
    esac
    printf '%s\n' "$RST"
}

# ---------- running scripts ----------
run_script() {
    local f=$1 needs_root=0 use_sudo=0 line="" rc=0 adm
    local -a ARGS=() extra=()
    echo
    case $f in
    *.sh)
        grep -Eq 'EUID -eq 0|Usage:[[:space:]]+sudo' "$f" && needs_root=1
        if ! is_root && command -v sudo >/dev/null 2>&1; then
            if (( needs_root )); then
                ask_yn "This script needs root. Run with sudo?" y && use_sudo=1
            else
                ask_yn "Run with sudo?" n && use_sudo=1
            fi
        elif ! is_root && (( needs_root )); then
            echo "${YEL}Warning: this script needs root and sudo was not found.${RST}"
        fi
        ;;
    *.ps1)
        if grep -qi '#Requires -RunAsAdministrator' "$f"; then
            adm=$("$PS_BIN" -NoProfile -Command "([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole('Administrator')" 2>/dev/null | tr -d '\r')
            if [[ $adm != "True" ]]; then
                echo "${YEL}This script needs an elevated session. Close this window and re-run toolkit.bat as Administrator.${RST}"
                ask_yn "Try anyway?" n || { pause; return; }
            fi
        fi
        if grep -q 'SupportsShouldProcess' "$f"; then
            ask_yn "This script can preview changes. Preview only (-WhatIf, no changes)?" y && ARGS+=("-WhatIf")
        fi
        ;;
    esac

    read -rp "Arguments (optional, Enter for none; see Usage/Examples above): " line || true
    if [[ -n $line ]]; then
        read -r -a extra <<<"$line"
        ARGS+=("${extra[@]}")
    fi

    local shown prefix=""
    (( use_sudo )) && prefix="sudo "
    case $f in
        *.sh)  shown="${prefix}bash ${f#"$ROOT"/} ${ARGS[*]}" ;;
        *.ps1) shown="$PS_BIN -File ${f#"$ROOT"/} ${ARGS[*]}" ;;
    esac
    printf '\n%sCommand:%s %s\n' "$B" "$RST" "$shown"
    ask_yn "Run now?" n || { echo "Cancelled."; pause; return; }

    printf '\n%s---------------- output ----------------%s\n' "$DIM" "$RST"
    trap 'printf "\n"' INT
    case $f in
        *.sh)
            if (( use_sudo )); then sudo bash "$f" "${ARGS[@]}"; else bash "$f" "${ARGS[@]}"; fi
            rc=$? ;;
        *.ps1)
            "$PS_BIN" -NoProfile -ExecutionPolicy Bypass -File "$(winpath "$f")" "${ARGS[@]}" | tr -d '\r'
            rc=${PIPESTATUS[0]} ;;
    esac
    trap - INT
    printf '%s---------------- end -------------------%s\n' "$DIM" "$RST"
    if (( rc == 0 )); then printf '%sFinished OK (exit 0)%s\n' "$GRN" "$RST"
    else printf '%sExited with code %s%s\n' "$RED" "$rc" "$RST"; fi
    printf '%s\t%s\t%s\texit=%s\n' "$(date '+%F %T')" "$PLATFORM" "${f#"$ROOT"/}" "$rc" >> "$LOG_FILE" 2>/dev/null
    pause
}

file_menu() {
    local f=$1
    local -a opts
    while true; do
        banner
        printf '\n %sFile:%s %s\n\n' "$B" "$RST" "${f#"$ROOT"/}"
        show_header "$f"
        opts=()
        if can_run "$f"; then opts+=("Run it"); else printf '%s%s%s\n' "$YEL" "$(why_cannot_run "$f")" "$RST"; fi
        opts+=("View full source")
        pick "Choose" "${opts[@]}"
        case $CHOICE in 0) return ;; -1) bye ;; esac
        case "${opts[CHOICE-1]}" in
            "Run it")           run_script "$f" ;;
            "View full source") view_file "$f" ;;
        esac
    done
}

scripts_menu() {
    local dir=$1 f tag
    local -a files=() labels=()
    for f in "$dir"/scripts/*; do
        [[ -f $f ]] || continue
        if can_run "$f"; then tag="${GRN}[run]${RST} "; else tag="${DIM}[view]${RST}"; fi
        files+=("$f"); labels+=("$tag ${f##*/}  ${DIM}$(describe "$f")${RST}")
    done
    if (( ${#files[@]} == 0 )); then echo "No scripts in this topic."; pause; return; fi
    while true; do
        banner
        pick "Scripts & config files in $(pretty_name "$dir")" "${labels[@]}"
        case $CHOICE in 0) return ;; -1) bye ;; esac
        file_menu "${files[CHOICE-1]}"
    done
}

browse_md() {  # browse_md <dir> <title> ; README first
    local dir=$1 title=$2 f
    local -a files=() labels=()
    if [[ -f $dir/README.md ]]; then
        files+=("$dir/README.md"); labels+=("$(head_title "$dir/README.md")  ${DIM}(README.md)${RST}")
    fi
    for f in "$dir"/*.md; do
        [[ -f $f && ${f##*/} != README.md ]] || continue
        files+=("$f"); labels+=("$(head_title "$f")  ${DIM}(${f##*/})${RST}")
    done
    if (( ${#files[@]} == 0 )); then echo "Nothing here yet."; pause; return; fi
    while true; do
        banner
        pick "$title" "${labels[@]}"
        case $CHOICE in 0) return ;; -1) bye ;; esac
        view_file "${files[CHOICE-1]}"
    done
}

topic_menu() {
    local dir=$1 section=$2
    while true; do
        banner
        printf '\n %s%s > %s%s\n' "$B" "$section" "$(pretty_name "$dir")" "$RST"
        pick "What would you like to do?" \
            "Read notes & guides" \
            "Scripts & config files (run / view)"
        case $CHOICE in 0) return ;; -1) bye ;; esac
        case $CHOICE in
            1) browse_md "$dir" "Notes & guides: $(pretty_name "$dir")" ;;
            2) scripts_menu "$dir" ;;
        esac
    done
}

section_menu() {
    local section=$1 title=$2 d note=""
    local -a dirs=() labels=()
    for d in "$ROOT/$section"/[0-9][0-9]-*/; do
        [[ -d $d ]] || continue
        d=${d%/}; dirs+=("$d")
        labels+=("$(pretty_name "$d")  ${DIM}($(count_files "$d") files)${RST}")
    done
    case $section in
        linux)   linux_runnable   || note="Scripts here are view-only on this platform (Linux or WSL needed to run them)." ;;
        windows) windows_runnable || note="Scripts here are view-only on this platform (Windows via toolkit.bat, or WSL, needed to run them)." ;;
    esac
    while true; do
        banner
        [[ -n $note ]] && printf '\n%s%s%s\n' "$YEL" "$note" "$RST"
        pick "$title" "${labels[@]}"
        case $CHOICE in 0) return ;; -1) bye ;; esac
        topic_menu "${dirs[CHOICE-1]}" "$section"
    done
}

# ---------- quick actions ----------
quick_menu() {
    local -a labels=() paths=()
    add() { labels+=("$1"); paths+=("$2"); }
    if linux_runnable; then
        add "[Linux]   System information"          linux/01-system-administration/scripts/system-info.sh
        add "[Linux]   Health check (CPU/RAM/disk)" linux/01-system-administration/scripts/health-check.sh
        add "[Linux]   Network diagnosis"           linux/03-networking/scripts/net-diagnose.sh
        add "[Linux]   Security audit (read-only)"  linux/04-security/scripts/security-audit.sh
        add "[Linux]   Top processes"               linux/06-services-processes/scripts/top-processes.sh
        add "[Linux]   Disk report"                 linux/07-storage-filesystems/scripts/disk-report.sh
        add "[Linux]   User audit"                  linux/08-users-permissions/scripts/user-audit.sh
        add "[Linux]   Failed SSH logins"           linux/13-logging-monitoring/scripts/failed-logins.sh
        add "[Linux]   Collect diagnostics bundle"  linux/11-troubleshooting/scripts/collect-diagnostics.sh
    fi
    if windows_runnable; then
        add "[Windows] System information"          windows/01-system-administration/scripts/System-Info.ps1
        add "[Windows] Health check"                windows/01-system-administration/scripts/Health-Check.ps1
        add "[Windows] Network diagnosis"           windows/03-networking/scripts/Net-Diagnose.ps1
        add "[Windows] Security audit (read-only)"  windows/04-security/scripts/Security-Audit.ps1
        add "[Windows] Top processes"               windows/06-services-processes/scripts/Top-Processes.ps1
        add "[Windows] Disk report"                 windows/07-storage-filesystems/scripts/Disk-Report.ps1
        add "[Windows] Local user audit"            windows/08-users-permissions/scripts/User-Audit.ps1
        add "[Windows] Event log summary"           windows/12-logging-monitoring/scripts/Event-Summary.ps1
        add "[Windows] Collect diagnostics bundle"  windows/10-troubleshooting/scripts/Collect-Diagnostics.ps1
    fi
    if (( ${#labels[@]} == 0 )); then
        echo; echo "${YEL}No runnable scripts on this platform ($(platform_label)).${RST}"
        echo "Use the Linux/Windows menus to read notes and view scripts."; pause; return
    fi
    while true; do
        banner
        pick "Quick actions (safe, mostly read-only)" "${labels[@]}"
        case $CHOICE in 0) return ;; -1) bye ;; esac
        run_script "$ROOT/${paths[CHOICE-1]}"
    done
}

# ---------- misc ----------
search_repo() {
    local kw out tmp
    banner
    echo
    read -rp "Search the whole toolkit for (word or phrase): " kw || return
    [[ -n $kw ]] || return
    out=$(cd "$ROOT" && grep -rIni --color=never --include='*.md' --include='*.sh' --include='*.ps1' \
          --include='*.yml' --include='*.conf' --include='*.ini' --include='*.service' --include='*.timer' \
          -- "$kw" . 2>/dev/null | sed 's#^\./##' | head -500)
    if [[ -z $out ]]; then echo "No matches for '$kw'."; pause; return; fi
    tmp=$(mktemp 2>/dev/null || echo "/tmp/toolkit-search.$$")
    { printf 'Search results for: %s   (file:line:text)\n\n' "$kw"; printf '%s\n' "$out"; } > "$tmp"
    view_file "$tmp"; rm -f "$tmp"
}

platform_info() {
    banner
    echo
    printf ' %-20s %s\n' "Repository:" "$ROOT"
    printf ' %-20s %s\n' "Platform:" "$(platform_label)"
    printf ' %-20s %s\n' "Bash:" "${BASH_VERSION}"
    printf ' %-20s %s\n' "PowerShell:" "${PS_BIN:-not available here}"
    printf ' %-20s %s\n' "Run Linux (.sh):" "$(linux_runnable && echo yes || echo 'no (view only)')"
    printf ' %-20s %s\n' "Run Windows (.ps1):" "$(windows_runnable && echo yes || echo 'no (view only)')"
    printf ' %-20s %s\n' "Run log:" "$LOG_FILE"
    if [[ -d $ROOT/.git ]] && command -v git >/dev/null 2>&1; then
        printf ' %-20s %s\n' "Git version:" "$(git -C "$ROOT" log -1 --format='%h %s' 2>/dev/null)"
    fi
    pause
}

update_repo() {
    banner; echo
    if [[ -d $ROOT/.git ]] && command -v git >/dev/null 2>&1; then
        git -C "$ROOT" pull --ff-only
    else
        echo "This copy is not a git clone. Re-clone the repository to get updates."
    fi
    pause
}

show_help() {
    banner
    cat <<HELP_TEXT

 ${B}How to use this launcher${RST}
  - Type a number and press Enter to choose. ${B}b${RST} goes back, ${B}q${RST} quits.
  - ${B}Linux / Windows toolkit${RST}: pick a topic, then read its notes or run its scripts.
  - ${B}Quick actions${RST}: one-step health, network, security and disk checks.
  - ${B}Labs / Cheat sheets / Docs${RST}: read in a pager (press ${B}q${RST} to leave it).
  - ${B}Search${RST}: finds a keyword in every note and script.

 ${B}Running scripts${RST}
  - You always see what the script does first, then the exact command, then a confirmation.
  - Linux scripts that need root offer to run with sudo.
  - PowerShell scripts that support -WhatIf offer a no-changes preview.
  - Arguments are split on spaces (quotes are not interpreted).
  - Every run is logged to $LOG_FILE

 ${B}Windows${RST}: double-click ${B}toolkit.bat${RST} (needs Git for Windows: winget install Git.Git).
 For admin-only scripts, right-click toolkit.bat -> Run as administrator.

 ${B}Safety${RST}: read scripts before running them, and try them in a VM first.
HELP_TEXT
    pause
}

main_menu() {
    while true; do
        banner
        pick "Main menu" \
            "Linux toolkit         - 14 topics: notes + Bash scripts" \
            "Windows toolkit       - 12 topics: notes + PowerShell scripts" \
            "Quick actions         - health, network, security, disk checks" \
            "Hands-on labs         - 14 labs, beginner to capstone" \
            "Cheat sheets" \
            "Learning path & docs" \
            "Search the whole repo" \
            "Platform info" \
            "Update toolkit (git pull)" \
            "Help"
        case $CHOICE in 0|-1) bye ;; esac
        case $CHOICE in
            1)  section_menu linux   "Linux toolkit" ;;
            2)  section_menu windows "Windows toolkit" ;;
            3)  quick_menu ;;
            4)  browse_md "$ROOT/labs"        "Hands-on labs" ;;
            5)  browse_md "$ROOT/cheatsheets" "Cheat sheets" ;;
            6)  browse_md "$ROOT/docs"        "Learning path & docs" ;;
            7)  search_repo ;;
            8)  platform_info ;;
            9)  update_repo ;;
            10) show_help ;;
        esac
    done
}

# ---------- entry ----------
case ${1:-} in
    -h|--help)    sed -n '2,14p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -v|--version) echo "SysAdmin Toolkit $VERSION"; exit 0 ;;
esac
detect_platform
main_menu
