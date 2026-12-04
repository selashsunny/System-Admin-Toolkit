# Script Style Guide

## Bash
- Shebang `#!/usr/bin/env bash`; `set -euo pipefail`
- Header comment: name, purpose, usage, requirements
- Quote variables: `"$var"`; use `[[ ]]`; prefer `$(...)` over backticks
- Use `local` in functions; `readonly` for constants
- Check dependencies: `command -v tool &>/dev/null || die "tool missing"`
- Temp files: `mktemp` + `trap 'rm -f "$tmp"' EXIT`
- Destructive actions: dry-run flag or confirmation
- Lint: `shellcheck script.sh`; format: `shfmt -w script.sh`

## PowerShell
- `[CmdletBinding()]`, typed parameters, validation attributes
- Comment-based help (`.SYNOPSIS`, `.EXAMPLE`)
- `SupportsShouldProcess` → `-WhatIf` / `-Confirm` for changes
- `Set-StrictMode`, `$ErrorActionPreference = 'Stop'`, try/catch
- Approved verbs (`Get-Verb`); return objects, not formatted text
- Lint: `Invoke-ScriptAnalyzer`; test: Pester

## General
No secrets in code · idempotent where possible · meaningful exit codes · log with timestamps.
