# SPDX-License-Identifier: AGPL-3.0-only
$ErrorActionPreference = 'Stop'
if (Get-Process -Name 'Reanimation inc' -ErrorAction SilentlyContinue) {
    throw '请先完全退出 Reanimation inc，再运行本脚本。'
}
$regPath = 'HKCU:\Software\Nuclear Games\Reanimation inc'
if (-not (Test-Path -LiteralPath $regPath)) {
    New-Item -Path $regPath -Force | Out-Null
}
# Unity PlayerPrefs stores strings as a null-terminated UTF-8 byte array in the registry.
[byte[]]$value = 67,104,105,110,101,115,101,0
New-ItemProperty -LiteralPath $regPath -Name 'I2 Language_h3293684300' -PropertyType Binary -Value $value -Force | Out-Null
Write-Host '已设为简体中文，重新启动游戏后生效。'
