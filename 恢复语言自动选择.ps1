# SPDX-License-Identifier: AGPL-3.0-only
$ErrorActionPreference = 'Stop'
if (Get-Process -Name 'Reanimation inc' -ErrorAction SilentlyContinue) {
    throw '请先完全退出 Reanimation inc，再运行本脚本。'
}
$regPath = 'HKCU:\Software\Nuclear Games\Reanimation inc'
if (Test-Path -LiteralPath $regPath) {
    Remove-ItemProperty -LiteralPath $regPath -Name 'I2 Language_h3293684300' -ErrorAction SilentlyContinue
}
Write-Host '已清除保存的语言偏好，下次启动将跟随系统语言。'
