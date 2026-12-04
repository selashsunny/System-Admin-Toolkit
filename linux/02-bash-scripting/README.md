# 💻 Bash & Shell Scripting

## Level: Beginner → Advanced

### Hello script
```bash
#!/usr/bin/env bash
echo "Hello, $USER"
```
```bash
chmod +x hello.sh && ./hello.sh
```

### Variables & quoting
```bash
name="World"
echo "Hello, $name"        # expands
echo 'Hello, $name'        # literal
files=$(ls | wc -l)        # command substitution
echo "${name:-default}"    # default if unset
echo "${#name}"            # length
```
**Always quote variables**: `"$var"`.

### Conditionals
```bash
if [[ -f /etc/passwd && -r /etc/passwd ]]; then
    echo "readable file"
elif [[ -d /etc ]]; then
    echo "directory"
else
    echo "nope"
fi
```
| Test | Meaning |
|------|---------|
| `-f` / `-d` / `-e` | file / directory / exists |
| `-r` `-w` `-x` | readable / writable / executable |
| `-z` / `-n` | empty / non-empty string |
| `-eq -ne -lt -gt` | numeric comparison |
| `==` `!=` | string comparison (in `[[ ]]`) |

### Loops
```bash
for i in {1..5}; do echo "$i"; done
for f in *.log; do gzip "$f"; done
while read -r line; do echo "$line"; done < file.txt
until ping -c1 -W1 8.8.8.8 &>/dev/null; do sleep 2; done
```

### Functions & arguments
```bash
greet() { local who=${1:-friend}; echo "Hi $who"; }
greet Alice
# $0 script  $1..$9 args  $# count  $@ all args  $? last exit code
```

### Arrays & associative arrays
```bash
arr=(a b c); echo "${arr[1]}" "${arr[@]}" "${#arr[@]}"
declare -A ports=([ssh]=22 [http]=80)
for k in "${!ports[@]}"; do echo "$k=${ports[$k]}"; done
```

### Text-processing toolbox
```bash
grep -E 'error|fail' app.log
sed -i 's/old/new/g' file
awk -F: '{print $1, $3}' /etc/passwd
cut -d, -f1,3 data.csv
sort | uniq -c | sort -nr
tr 'a-z' 'A-Z'
xargs, tee, head, tail -f
```

### Robust scripts checklist
- `set -euo pipefail`
- `trap cleanup EXIT`
- Validate input, quote variables, use `mktemp`
- Lint with `shellcheck`, format with `shfmt`

### Examples
- [`scripts/menu.sh`](scripts/menu.sh) - interactive menu
- [`scripts/bulk-rename.sh`](scripts/bulk-rename.sh) - rename files safely with dry-run
- [`scripts/log-analyzer.sh`](scripts/log-analyzer.sh) - top IPs/errors from a web log
- [`../../templates/script-template.sh`](../../templates/script-template.sh) - production-style template
