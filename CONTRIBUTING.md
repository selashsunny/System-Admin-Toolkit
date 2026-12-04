# Contributing

Thanks for helping improve this toolkit!

## Ground rules
1. **Safe by default** - destructive scripts must support a dry-run or ask for confirmation.
2. **Document it** - every script starts with a header: purpose, usage, requirements, tested OS.
3. **Bash scripts** use `#!/usr/bin/env bash` and `set -euo pipefail`; check with `shellcheck`.
4. **PowerShell scripts** use `[CmdletBinding()]`, parameters and comment-based help; check with `PSScriptAnalyzer`.
5. **Never commit** secrets, keys, passwords, real IPs or company data.
6. Keep notes short and practical: *what it is -> command -> example -> gotcha*.

## Workflow
```bash
git checkout -b feature/my-topic
# make changes
git commit -m "linux/networking: add dns troubleshooting guide"
git push origin feature/my-topic
```
Then open a Pull Request describing what you added and where you tested it.
