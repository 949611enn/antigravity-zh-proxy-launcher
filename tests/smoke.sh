#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
bash -n "$ROOT/install.sh"
bash -n "$ROOT/uninstall.sh"
for mode in full proxy zh; do bash "$ROOT/install.sh" --mode "$mode" --dry-run | grep -q "模式: $mode"; done
grep -q 'ValidateSet.*full.*proxy.*zh' "$ROOT/install.ps1"
grep -q 'AGY_PROXY_SERVER' "$ROOT/install.sh"
grep -q 'AGY_PROXY_SERVER' "$ROOT/install.ps1"
if command -v pwsh >/dev/null 2>&1; then
  pwsh -NoProfile -Command "[void][scriptblock]::Create((Get-Content -Raw '$ROOT/install.ps1')); [void][scriptblock]::Create((Get-Content -Raw '$ROOT/uninstall.ps1'))"
fi
echo "smoke test passed"
