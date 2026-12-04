param(
    [ValidateSet('full','proxy','zh')][string]$Mode = 'full',
    [string]$HttpProxy = 'http://127.0.0.1:7890',
    [string]$SocksProxy = 'socks5h://127.0.0.1:7891',
    [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
$UpstreamCommit = '0d1419b2c3e3c1b3a0a2987cf23b1cd5c15e339e'
$OverlayCommit = 'c282fef12ae221c2b064145777e14e6a3058acb7'
$Names = @{ full = 'Antigravity 中文代理'; proxy = 'Antigravity 代理'; zh = 'Antigravity 中文' }
$AppName = $Names[$Mode]
$Support = Join-Path $env:LOCALAPPDATA 'antigravity-zh-proxy'
$Desktop = [Environment]::GetFolderPath('Desktop')
$Shortcut = Join-Path $Desktop ($AppName + '.cmd')

if ($DryRun) { Write-Host "[dry-run] Mode=$Mode Shortcut=$Shortcut HTTP=$HttpProxy SOCKS=$SocksProxy"; return }
$Temp = Join-Path ([IO.Path]::GetTempPath()) ('agy-proxy-' + [Guid]::NewGuid().ToString('N'))
try {
    $Source = $null
    if ($Mode -ne 'proxy') {
        New-Item -ItemType Directory -Force $Temp | Out-Null
        $Archive = Join-Path $Temp 'source.zip'
        Invoke-WebRequest -UseBasicParsing "https://github.com/guuguo/antigravity-zh-launcher/archive/$UpstreamCommit.zip" -OutFile $Archive
        Expand-Archive -Force $Archive $Temp
        $Source = Get-ChildItem $Temp -Directory | Where-Object Name -like 'antigravity-zh-launcher-*' | Select-Object -First 1
        if (-not $Source) { throw '汉化组件压缩包结构异常。' }
        $Agy = Join-Path $Source.FullName 'bin\agy-zh.ps1'
        $Text = [IO.File]::ReadAllText($Agy)
        $Old = '$null = Start-AntigravityProcess -ExePath $origExe -Arguments @("--remote-debugging-port=$port", ''--remote-debugging-address=127.0.0.1'')'
        $New = '$launchArgs = @("--remote-debugging-port=$port", ''--remote-debugging-address=127.0.0.1'')' + "`r`n" +
               '        if ($env:AGY_PROXY_SERVER) { $launchArgs += "--proxy-server=$($env:AGY_PROXY_SERVER)" }' + "`r`n" +
               '        $null = Start-AntigravityProcess -ExePath $origExe -Arguments $launchArgs'
        if (-not $Text.Contains($Old)) { throw '上游 Windows 启动代码与预期不符，已停止安装。' }
        [IO.File]::WriteAllText($Agy, $Text.Replace($Old, $New), [Text.UTF8Encoding]::new($true))
        $PreviousOverlay = $env:AGY_ZH_OVERLAY_URL
        $env:AGY_ZH_OVERLAY_URL = "https://raw.githubusercontent.com/yuexps/Antigravity-Hans/$OverlayCommit/resources/antigravity-hans-overlay.js"
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Source.FullName 'install.ps1') --no-shortcut
        if ($LASTEXITCODE -ne 0) { throw "汉化组件安装失败 ($LASTEXITCODE)。" }
        $env:AGY_ZH_OVERLAY_URL = $PreviousOverlay
        New-Item -ItemType Directory -Force $Support | Out-Null
        Copy-Item -Force (Join-Path $Source.FullName 'uninstall.ps1') (Join-Path $Support 'upstream-uninstall.ps1')
    }

    New-Item -ItemType Directory -Force $Support | Out-Null
    @{ http = $HttpProxy; socks = $SocksProxy } | ConvertTo-Json | Set-Content -Encoding UTF8 (Join-Path $Support 'config.json')
    @'
param([ValidateSet('full','proxy','zh')][string]$Mode)
$ErrorActionPreference = 'Stop'
$Support = Join-Path $env:LOCALAPPDATA 'antigravity-zh-proxy'
$Config = Get-Content -Raw (Join-Path $Support 'config.json') | ConvertFrom-Json
function Fail([string]$Message) { $null = (New-Object -ComObject WScript.Shell).Popup($Message, 0, 'Antigravity 启动器', 0x10); exit 1 }
$Candidates = @(
    (Join-Path $env:LOCALAPPDATA 'Programs\Antigravity\Antigravity.exe'),
    (Join-Path $env:LOCALAPPDATA 'Antigravity\Antigravity.exe'),
    (Join-Path $env:ProgramFiles 'Antigravity\Antigravity.exe')
)
$Exe = $Candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $Exe) { Fail '未找到官方 Antigravity.exe，请先安装 Antigravity。' }
if ($Mode -ne 'zh') {
    $Uri = [Uri]$Config.http
    $Client = [Net.Sockets.TcpClient]::new()
    try { if (-not $Client.ConnectAsync($Uri.Host, $Uri.Port).Wait(1500)) { Fail "无法连接代理 $($Uri.Host):$($Uri.Port)" } } catch { Fail "无法连接代理 $($Uri.Host):$($Uri.Port)" } finally { $Client.Dispose() }
    $env:HTTP_PROXY = $Config.http; $env:HTTPS_PROXY = $Config.http
    $env:http_proxy = $Config.http; $env:https_proxy = $Config.http
    $env:ALL_PROXY = $Config.socks; $env:all_proxy = $Config.socks
    $env:NO_PROXY = 'localhost,127.0.0.1,::1'; $env:no_proxy = $env:NO_PROXY
}
if ($Mode -eq 'proxy') { Start-Process $Exe -ArgumentList "--proxy-server=$($Config.http)"; return }
$Agy = Join-Path $env:LOCALAPPDATA 'antigravity-zh-launcher\bin\agy-zh.ps1'
if (-not (Test-Path $Agy)) { Fail '未找到汉化组件，请重新运行安装脚本。' }
if ($Mode -eq 'full') { $env:AGY_PROXY_SERVER = $Config.http }
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Agy --lang zh-CN start --nogui
'@ | Set-Content -Encoding UTF8 (Join-Path $Support 'launch.ps1')

    $Cmd = "@echo off`r`npowershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$Support\launch.ps1`" -Mode $Mode`r`n"
    [IO.File]::WriteAllText($Shortcut, $Cmd, [Text.Encoding]::Default)
    Write-Host "安装完成：$Shortcut（模式: $Mode）"
} finally {
    if (Test-Path $Temp) { Remove-Item -Recurse -Force $Temp }
}
