# Antigravity 中文与代理启动器

为 Google Antigravity 提供可独立选择的 **中文界面** 和 **Clash 代理**。支持 macOS 与 Windows，不需要开启 Clash TUN，也不会修改官方 Antigravity 程序文件。

## 功能模式

| 模式 | 中文界面 | Clash 代理 | 适合谁 |
|---|---:|---:|---|
| `full`（默认） | ✅ | ✅ | 国内网络环境，希望一个入口全部解决 |
| `proxy` | ❌ | ✅ | 只存在网络问题，不希望使用非官方汉化 |
| `zh` | ✅ | ❌ | 网络已经正常，只需要中文界面 |

三种模式可以同时安装，各自生成独立入口，互不覆盖。

## 安装后的效果

![Antigravity 中文界面语言菜单](docs/images/antigravity-hans-menu.png)

> macOS 完整模式效果（截图已做隐私脱敏）：界面语言已切换为中文，并提供中文/英文快速切换、入口位置选择、汉化更新检查和退出汉化注入等操作。

安装成功后不会替换官方 Antigravity，而是额外生成一个可以直接双击的启动入口：

| 安装模式 | macOS 生成入口 | Windows 生成入口 | 启动后的效果 |
|---|---|---|---|
| `full` | `~/Applications/Antigravity 中文代理.app` | 桌面 `Antigravity 中文代理.cmd` | 中文界面、中文回答偏好、所有 Antigravity 子进程通过 Clash 联网 |
| `proxy` | `~/Applications/Antigravity 代理.app` | 桌面 `Antigravity 代理.cmd` | 保持官方英文界面，仅让 Antigravity 进程通过 Clash 联网 |
| `zh` | `~/Applications/Antigravity 中文.app` | 桌面 `Antigravity 中文.cmd` | 中文界面和中文回答偏好，网络连接方式保持不变 |

使用默认的完整模式后，预期效果如下：

1. Clash 保持普通代理模式，**TUN 可以关闭**。
2. 双击“Antigravity 中文代理”。
3. 启动器先检查 `127.0.0.1:7890` 是否可以连接；代理未启动时会直接提示，不会无代理启动。
4. Antigravity 界面显示“新建对话、自动化、插件、设置”等中文文字。
5. Antigravity 主界面及后台语言服务的 Google API 请求都经过 Clash。
6. 官方 Antigravity 图标仍然保留，点击官方入口时仍是原始启动方式。

### 生成的辅助文件

macOS：

```text
~/Applications/Antigravity 中文代理.app
~/Library/Application Support/Antigravity Zh Proxy/
~/.local/bin/agy-zh                       # 安装汉化模式时生成
~/.gemini/config/plugins/antigravity-zh-prompt/
```

Windows：

```text
桌面\Antigravity 中文代理.cmd
%LOCALAPPDATA%\antigravity-zh-proxy\
%LOCALAPPDATA%\antigravity-zh-launcher\  # 安装汉化模式时生成
%USERPROFILE%\.gemini\config\plugins\antigravity-zh-prompt\
```

只安装 `proxy` 模式时，不会生成 `agy-zh`、中文 Prompt 插件或其他汉化文件。

## 使用前准备

1. 安装官方 Google Antigravity。
2. 如果使用 `full` 或 `proxy` 模式，请先启动 Clash。
3. 默认使用以下本机端口：
   - HTTP/Mixed：`127.0.0.1:7890`
   - SOCKS：`127.0.0.1:7891`

Clash Party、Clash Verge Rev 等客户端都可以使用，只要端口对应即可。

## macOS 安装

### 中文 + 代理（推荐）

```bash
curl -fsSL https://raw.githubusercontent.com/949611enn/antigravity-zh-proxy-launcher/main/install.sh | bash
```

安装入口：`~/Applications/Antigravity 中文代理.app`

### 仅代理

```bash
curl -fsSL https://raw.githubusercontent.com/949611enn/antigravity-zh-proxy-launcher/main/install.sh | bash -s -- --mode proxy
```

安装入口：`~/Applications/Antigravity 代理.app`

此模式不会下载或安装任何汉化组件。

### 仅汉化

```bash
curl -fsSL https://raw.githubusercontent.com/949611enn/antigravity-zh-proxy-launcher/main/install.sh | bash -s -- --mode zh
```

安装入口：`~/Applications/Antigravity 中文.app`

此模式不会检查 Clash，也不会设置代理环境变量。

## Windows 安装

打开 **Windows PowerShell**，选择需要的模式运行。安装完成后，桌面会生成对应启动入口。

### 中文 + 代理（推荐）

```powershell
irm https://raw.githubusercontent.com/949611enn/antigravity-zh-proxy-launcher/main/install.ps1 | iex
```

### 仅代理

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/949611enn/antigravity-zh-proxy-launcher/main/install.ps1))) -Mode proxy
```

### 仅汉化

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/949611enn/antigravity-zh-proxy-launcher/main/install.ps1))) -Mode zh
```

如果 PowerShell 阻止脚本执行，可以只对当前窗口临时放行：

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```

## 修改 Clash 端口

### macOS

下面示例将 HTTP/Mixed 端口改为 `7897`，SOCKS 端口改为 `7898`。自定义端口时请先下载脚本再执行：

```bash
curl -fsSL https://raw.githubusercontent.com/949611enn/antigravity-zh-proxy-launcher/main/install.sh -o /tmp/agy-install.sh
AGY_HTTP_PROXY=http://127.0.0.1:7897 AGY_SOCKS_PROXY=socks5h://127.0.0.1:7898 bash /tmp/agy-install.sh
```

### Windows

```powershell
$script = [scriptblock]::Create((irm https://raw.githubusercontent.com/949611enn/antigravity-zh-proxy-launcher/main/install.ps1))
& $script -Mode full -HttpProxy http://127.0.0.1:7897 -SocksProxy socks5h://127.0.0.1:7898
```

重新运行安装命令即可更新配置。

## 日常使用

安装完成后，不要再通过安装脚本启动。以后直接双击生成的入口即可：

- 完整模式：`Antigravity 中文代理`
- 仅代理：`Antigravity 代理`
- 仅汉化：`Antigravity 中文`

完整模式和仅代理模式会先检测 Clash 端口；Clash 未启动时会显示提示，而不是让 Antigravity 在无代理状态下启动。

## 如何确认生效

### 检查中文

界面中应显示“新建对话、自动化、插件、设置”等中文文字。少量新增界面可能仍为英文，这通常是上游词库尚未覆盖，不影响功能。

### 检查代理

1. 保持 Clash 的 TUN 模式关闭。
2. 从本项目生成的代理入口启动 Antigravity。
3. 打开 Clash 的连接记录。
4. 确认 `googleapis.com`、`googleusercontent.com` 等请求经过代理节点。

macOS 日志：

```text
~/Library/Logs/antigravity-zh-proxy.log
```

Windows 汉化日志：

```text
%LOCALAPPDATA%\antigravity-zh-launcher\logs\agy-zh.log
```

## 卸载

先下载本仓库，或在仓库目录中执行以下命令。

### macOS

```bash
# 卸载完整模式
bash uninstall.sh

# 卸载指定模式
bash uninstall.sh --mode proxy
bash uninstall.sh --mode zh

# 卸载全部入口
bash uninstall.sh --all

# 卸载全部入口并清理汉化组件
bash uninstall.sh --all --purge
```

### Windows

```powershell
# 卸载完整模式
.\uninstall.ps1

# 卸载指定模式
.\uninstall.ps1 -Mode proxy
.\uninstall.ps1 -Mode zh

# 卸载全部入口
.\uninstall.ps1 -All

# 卸载全部入口并清理汉化组件
.\uninstall.ps1 -All -Purge
```

卸载不会删除官方 Antigravity，也不会删除 Antigravity 的聊天记录。

## 常见问题

### 必须开启 Clash TUN 吗？

不需要。启动器同时设置代理环境变量和 Electron 的 `--proxy-server` 参数，使主界面及后台语言服务通过 Clash 端口连接。

### 为什么不能只做成 Antigravity 插件？

插件在 Antigravity 启动后才加载，不能给主进程注入代理环境变量或 Electron 参数，也不能在界面加载前启动 CDP 汉化。因此本项目使用外部启动入口处理网络和界面，内部 Prompt 插件负责中文回答偏好。

### 为什么官方入口仍然是英文或无法联网？

本项目不会修改官方入口。请从安装后生成的“中文代理 / 代理 / 中文”入口启动。

### 安装后出现多个入口怎么办？

每种模式会生成一个入口。只安装需要的模式，或使用卸载命令移除不需要的模式。

### 更新 Antigravity 后汉化失效怎么办？

先重新运行安装命令。如果仍无效，可能是 Antigravity 的界面结构已经变化，需要等待本项目更新上游固定版本。

## 安全与风险

- 本项目不是 Google 官方项目。
- 仅代理模式不安装汉化，风险最低。
- 中文界面使用本机 CDP 注入，不上传账号、Cookie 或聊天内容，但属于非官方界面修改，无法保证未来始终兼容 Google 的产品更新或使用规则。
- 安装器固定了上游提交版本，避免上游更新后在用户不知情时自动改变执行代码。
- 建议在运行远程一键安装命令前先阅读 `install.sh` 或 `install.ps1`。

## 技术来源

中文功能基于：

- [guuguo/antigravity-zh-launcher](https://github.com/guuguo/antigravity-zh-launcher)
- [yuexps/Antigravity-Hans](https://github.com/yuexps/Antigravity-Hans)

官方 Antigravity 程序文件始终保持不变。

## 开发检查

```bash
bash tests/smoke.sh
```

## License

本仓库代码使用 MIT License；第三方项目遵循各自仓库的许可证。
