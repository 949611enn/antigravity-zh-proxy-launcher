#!/usr/bin/env bash
set -euo pipefail
MODE="full"
REMOVE_ALL=false
PURGE=false
APP_DIR="${AGY_PROXY_APP_DIR:-$HOME/Applications}"
SUPPORT="$HOME/Library/Application Support/Antigravity Zh Proxy"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --mode) MODE="$2"; shift 2 ;;
    --mode=*) MODE="${1#*=}"; shift ;;
    --all) REMOVE_ALL=true; shift ;;
    --purge) PURGE=true; shift ;;
    -h|--help) echo '用法: bash uninstall.sh [--mode full|proxy|zh] [--all] [--purge]'; exit 0 ;;
    *) echo "[错误] 未知参数: $1" >&2; exit 1 ;;
  esac
done

remove_mode() {
  local mode="$1" name
  case "$mode" in full) name="Antigravity 中文代理" ;; proxy) name="Antigravity 代理" ;; zh) name="Antigravity 中文" ;; *) echo "[错误] 未知模式: $mode" >&2; exit 1 ;; esac
  if [[ "$mode" != proxy ]]; then "$HOME/.local/bin/agy-zh" --lang zh-CN stop >/dev/null 2>&1 || true; fi
  rm -rf "$APP_DIR/$name.app"
  rm -f "$SUPPORT/$mode.conf"
  echo "已移除：$name"
}

if [[ "$REMOVE_ALL" == true ]]; then for mode in full proxy zh; do remove_mode "$mode"; done; else remove_mode "$MODE"; fi
if [[ "$PURGE" == true && -x "$SUPPORT/upstream-uninstall.sh" ]]; then bash "$SUPPORT/upstream-uninstall.sh" --lang zh-CN --purge; fi
if [[ ! -e "$APP_DIR/Antigravity 中文代理.app" && ! -e "$APP_DIR/Antigravity 代理.app" && ! -e "$APP_DIR/Antigravity 中文.app" ]]; then rm -rf "$SUPPORT"; fi
echo "官方 Antigravity.app 及聊天配置未改动。"
