param([ValidateSet('full','proxy','zh')][string]$Mode = 'full', [switch]$All, [switch]$Purge)
$ErrorActionPreference = 'Stop'
$Names = @{ full = 'Antigravity 中文代理'; proxy = 'Antigravity 代理'; zh = 'Antigravity 中文' }
$Support = Join-Path $env:LOCALAPPDATA 'antigravity-zh-proxy'
$Desktop = [Environment]::GetFolderPath('Desktop')
$Modes = if ($All) { @('full','proxy','zh') } else { @($Mode) }
foreach ($Item in $Modes) {
    if ($Item -ne 'proxy') {
        $Agy = Join-Path $env:LOCALAPPDATA 'antigravity-zh-launcher\bin\agy-zh.ps1'
        if (Test-Path $Agy) { & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Agy --lang zh-CN stop 2>$null | Out-Null }
    }
    Remove-Item -Force (Join-Path $Desktop ($Names[$Item] + '.cmd')) -ErrorAction SilentlyContinue
    Write-Host "已移除：$($Names[$Item])"
}
if ($Purge) {
    $Upstream = Join-Path $Support 'upstream-uninstall.ps1'
    if (Test-Path $Upstream) { & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Upstream --lang zh-CN --purge }
}
$Remaining = @($Names.Values | Where-Object { Test-Path (Join-Path $Desktop ($_ + '.cmd')) })
if ($Remaining.Count -eq 0 -and (Test-Path $Support)) { Remove-Item -Recurse -Force $Support }
Write-Host '官方 Antigravity 及聊天配置未改动。'
