# Lab 04 - Bash Scripting: Build a Backup Tool 🟢
**Time:** 60 min

## Goal
Write `mybackup.sh <source> <dest>` that creates a timestamped tar.gz, verifies it, and keeps the last 5.

## Requirements
- `#!/usr/bin/env bash`, `set -euo pipefail`
- Validate arguments and that the source exists
- Log to `~/mybackup.log` with timestamps
- Exit non-zero on failure
- Use a function and `trap`

## Starter
```bash
#!/usr/bin/env bash
set -euo pipefail
src=${1:?usage: $0 <source> <dest>}
dst=${2:?usage: $0 <source> <dest>}
# TODO: create dest, tar, verify with `tar -tzf`, rotate old archives, log everything
```

## Compare
When done, compare with [`linux/12-automation/scripts/backup-with-rotation.sh`](../linux/12-automation/scripts/backup-with-rotation.sh).

## Verify
Run 7 times (`sleep 1` between) → only 5 archives remain; run with a missing source → error + non-zero (`echo $?`).

## Challenge
Add `--dry-run` and `--exclude PATTERN` options using `getopts`; lint with `shellcheck`.
