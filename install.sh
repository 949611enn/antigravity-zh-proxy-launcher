#!/usr/bin/env bash
set -euo pipefail

UPSTREAM_COMMIT="0d1419b2c3e3c1b3a0a2987cf23b1cd5c15e339e"
OVERLAY_COMMIT="c282fef12ae221c2b064145777e14e6a3058acb7"
MODE="full"
DRY_RUN=false
HTTP_PROXY_URL="${AGY_HTTP_PROXY:-http://127.0.0.1:7890}"
SOCKS_PROXY_URL="${AGY_SOCKS_PROXY:-socks5h://127.0.0.1:7891}"
APP_DIR="${AGY_PROXY_APP_DIR:-$HOME/Applications}"
SUPPORT="$HOME/Library/Application Support/Antigravity Zh Proxy"
TMP_DIR=""

usage() {
  cat <<'EOF'
用法: bash install.sh [--mode full|proxy|zh] [--dry-run]

模式:
  full    中文界面 + Clash 代理（默认）
  proxy   仅使用 Clash 代理，不安装汉化
  zh      仅安装中文界面，不设置代理

环境变量:
  AGY_HTTP_PROXY     HTTP/Mixed 代理，默认 http://127.0.0.1:7890
  AGY_SOCKS_PROXY    SOCKS 代理，默认 socks5h://127.0.0.1:7891
  AGY_PROXY_APP_DIR  App 安装目录，默认 ~/Applications
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --mode) [[ $# -ge 2 ]] || { echo "[错误] --mode 缺少值" >&2; exit 1; }; MODE="$2"; shift 2 ;;
    --mode=*) MODE="${1#*=}"; shift ;;
    --dry-run) DRY_RUN=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "[错误] 未知参数: $1" >&2; usage >&2; exit 1 ;;
  esac
done
case "$MODE" in
  full) APP_NAME="Antigravity 中文代理" ;;
  proxy) APP_NAME="Antigravity 代理" ;;
  zh) APP_NAME="Antigravity 中文" ;;
  *) echo "[错误] --mode 仅支持 full、proxy、zh。" >&2; exit 1 ;;
esac
APP="$APP_DIR/$APP_NAME.app"

[[ "$(uname -s)" == Darwin ]] || { echo "[错误] macOS 请使用 install.sh；Windows 请使用 install.ps1。" >&2; exit 1; }
[[ -x /Applications/Antigravity.app/Contents/MacOS/Antigravity || -x "$HOME/Applications/Antigravity.app/Contents/MacOS/Antigravity" ]] || {
  echo "[错误] 未找到官方 Antigravity.app，请先安装到 /Applications 或 ~/Applications。" >&2
  exit 1
}
if [[ "$MODE" != zh ]]; then command -v nc >/dev/null || { echo "[错误] 缺少系统工具 nc。" >&2; exit 1; }; fi
if [[ "$MODE" != proxy ]]; then
  for cmd in curl python3 tar; do command -v "$cmd" >/dev/null || { echo "[错误] 缺少系统工具: $cmd" >&2; exit 1; }; done
fi

if [[ "$DRY_RUN" == true ]]; then
  printf '[dry-run] 模式: %s\n应用: %s\nHTTP: %s\nSOCKS: %s\n' "$MODE" "$APP" "$HTTP_PROXY_URL" "$SOCKS_PROXY_URL"
  exit 0
fi

SOURCE_ROOT=""
if [[ "$MODE" != proxy ]]; then
  TMP_DIR="$(mktemp -d)"
  trap '[[ -n "$TMP_DIR" ]] && rm -rf "$TMP_DIR"' EXIT
  echo "[1/4] 下载固定版本的汉化组件…"
  curl -fsSL --retry 2 --connect-timeout 15 \
    "https://codeload.github.com/guuguo/antigravity-zh-launcher/tar.gz/$UPSTREAM_COMMIT" \
    -o "$TMP_DIR/source.tar.gz"
  tar -xzf "$TMP_DIR/source.tar.gz" -C "$TMP_DIR"
  SOURCE_ROOT="$(find "$TMP_DIR" -maxdepth 1 -type d -name 'antigravity-zh-launcher-*' -print -quit)"
  [[ -n "$SOURCE_ROOT" ]] || { echo "[错误] 汉化组件压缩包结构异常。" >&2; exit 1; }

  python3 - "$SOURCE_ROOT/bin/agy-zh" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
text = path.read_text(encoding="utf-8")
old = '''    subprocess.Popen(
        [main_exe, f"--remote-debugging-port={port}", "--remote-debugging-address=127.0.0.1"],
'''
new = '''    launch_args = [main_exe, f"--remote-debugging-port={port}", "--remote-debugging-address=127.0.0.1"]
    proxy_server = os.environ.get("AGY_PROXY_SERVER", "").strip()
    if proxy_server:
        launch_args.append(f"--proxy-server={proxy_server}")
    subprocess.Popen(
        launch_args,
'''
if old not in text:
    raise SystemExit("[错误] 上游启动代码与预期不符，已停止安装。")
path.write_text(text.replace(old, new, 1), encoding="utf-8")
PY
  OVERLAY_URL="https://raw.githubusercontent.com/yuexps/Antigravity-Hans/$OVERLAY_COMMIT/resources/antigravity-hans-overlay.js"
  AGY_ZH_OVERLAY_URL="$OVERLAY_URL" bash "$SOURCE_ROOT/install.sh" --no-shortcut
  mkdir -p "$SUPPORT"
  cp "$SOURCE_ROOT/uninstall.sh" "$SUPPORT/upstream-uninstall.sh"
  chmod 755 "$SUPPORT/upstream-uninstall.sh"
else
  echo "[1/4] 仅代理模式：跳过汉化组件。"
fi

echo "[2/4] 写入启动配置…"
mkdir -p "$SUPPORT" "$APP_DIR" "$APP/Contents/MacOS"
printf 'HTTP_PROXY_URL=%s\nSOCKS_PROXY_URL=%s\n' "$HTTP_PROXY_URL" "$SOCKS_PROXY_URL" > "$SUPPORT/$MODE.conf"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleDisplayName</key><string>$APP_NAME</string>
  <key>CFBundleExecutable</key><string>launcher</string>
  <key>CFBundleIdentifier</key><string>io.github.antigravity-zh-proxy-launcher.$MODE</string>
  <key>CFBundleName</key><string>$APP_NAME</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleVersion</key><string>2</string>
  <key>LSUIElement</key><true/>
</dict></plist>
PLIST

printf '#!/usr/bin/env bash\nMODE=%q\nAPP_NAME=%q\n' "$MODE" "$APP_NAME" > "$APP/Contents/MacOS/launcher"
cat >> "$APP/Contents/MacOS/launcher" <<'LAUNCHER'
set -u
SUPPORT="$HOME/Library/Application Support/Antigravity Zh Proxy"
CONFIG="$SUPPORT/$MODE.conf"
LOG="$HOME/Library/Logs/antigravity-zh-proxy.log"
AGY_ZH="$HOME/.local/bin/agy-zh"
TARGET="/Applications/Antigravity.app/Contents/MacOS/Antigravity"
[[ -x "$TARGET" ]] || TARGET="$HOME/Applications/Antigravity.app/Contents/MacOS/Antigravity"

alert() {
  /usr/bin/osascript - "$1" <<'OSA' >/dev/null
on run argv
  display alert "Antigravity 启动器" message (item 1 of argv) as warning
end run
OSA
  exit 1
}

[[ -x "$TARGET" && -r "$CONFIG" ]] || alert "安装不完整，请重新运行安装脚本。"
HTTP_PROXY_URL="$(/usr/bin/sed -n 's/^HTTP_PROXY_URL=//p' "$CONFIG" | /usr/bin/head -n 1)"
SOCKS_PROXY_URL="$(/usr/bin/sed -n 's/^SOCKS_PROXY_URL=//p' "$CONFIG" | /usr/bin/head -n 1)"

if [[ "$MODE" != zh ]]; then
  authority="${HTTP_PROXY_URL#*://}"; host="${authority%:*}"; port="${authority##*:}"
  /usr/bin/nc -z "$host" "$port" >/dev/null 2>&1 || alert "无法连接代理 ${host}:${port}，请先启动 Clash 并检查端口。"
  export HTTP_PROXY="$HTTP_PROXY_URL" HTTPS_PROXY="$HTTP_PROXY_URL" http_proxy="$HTTP_PROXY_URL" https_proxy="$HTTP_PROXY_URL"
  export ALL_PROXY="$SOCKS_PROXY_URL" all_proxy="$SOCKS_PROXY_URL"
  export NO_PROXY="localhost,127.0.0.1,::1" no_proxy="localhost,127.0.0.1,::1"
fi

if [[ "$MODE" == proxy ]]; then
  exec "$TARGET" "--proxy-server=$HTTP_PROXY_URL" >> "$LOG" 2>&1
fi
[[ -x "$AGY_ZH" ]] || alert "未找到汉化组件，请重新运行安装脚本。"
if [[ "$MODE" == full ]]; then export AGY_PROXY_SERVER="$HTTP_PROXY_URL"; fi
exec "$AGY_ZH" --lang zh-CN start --nogui >> "$LOG" 2>&1
LAUNCHER
chmod 755 "$APP/Contents/MacOS/launcher"
/usr/bin/codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true

echo "[3/4] 已创建：${APP}"
echo "[4/4] 安装完成（模式: ${MODE}）。"
