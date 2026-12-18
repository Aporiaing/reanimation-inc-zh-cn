# SPDX-License-Identifier: AGPL-3.0-only
[CmdletBinding()]
param(
    [string]$GameData
)

$ErrorActionPreference = 'Stop'
$patchHash    = 'D8D945A4C606CCF38A5A0E15BE354C6ECB17572B4162629DC693401B955DBAC9'
$originalHash = '06BFDC7FA6138C55C6764CB0C053A30FFEF5F6EE94316E158FA65F15EC60325B'

function Find-GameData {
    $roots = [System.Collections.Generic.List[string]]::new()
    $steam = Get-ItemProperty -LiteralPath 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue
    if ($steam -and $steam.SteamPath) { $roots.Add(($steam.SteamPath -replace '/', '\')) }
    if (${env:ProgramFiles(x86)}) { $roots.Add((Join-Path ${env:ProgramFiles(x86)} 'Steam')) }
    if ($env:ProgramFiles) { $roots.Add((Join-Path $env:ProgramFiles 'Steam')) }
    foreach ($root in @($roots.ToArray())) {
        $vdf = Join-Path $root 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf -PathType Leaf) {
            foreach ($match in [regex]::Matches((Get-Content -LiteralPath $vdf -Raw), '"path"\s+"([^"]+)"')) {
                $library = $match.Groups[1].Value -replace '\\\\', '\'
                if ($library -and $library -notin $roots) { $roots.Add($library) }
            }
        }
    }
    foreach ($root in $roots) {
        $candidate = Join-Path $root 'steamapps\common\Reanimation Inc\Reanimation inc_Data'
        if (Test-Path -LiteralPath (Join-Path $candidate 'resources.assets') -PathType Leaf) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }
    return $null
}

if (Get-Process -Name 'Reanimation inc' -ErrorAction SilentlyContinue) {
    throw '请先完全退出 Reanimation inc，再运行本脚本。'
}
if (-not $GameData) { $GameData = Find-GameData }
if (-not $GameData) {
    throw '未能自动找到游戏。请用 -GameData 指定 Reanimation inc_Data 文件夹。'
}
if (Test-Path -LiteralPath (Join-Path $GameData 'Reanimation inc_Data\resources.assets') -PathType Leaf) {
    $GameData = Join-Path $GameData 'Reanimation inc_Data'
}
$target = Join-Path $GameData 'resources.assets'
$backup = Join-Path $GameData 'resources.assets.original'
if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
    throw "找不到游戏词库：$target。"
}
$targetHash = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash
if ($targetHash -eq $originalHash) {
    Write-Host '当前已经是原始词库，无需恢复。'
} elseif ($targetHash -eq $patchHash) {
    if (-not (Test-Path -LiteralPath $backup -PathType Leaf)) {
        throw '找不到安装时生成的原版备份。可退出游戏后在 Steam 中验证游戏文件完整性。'
    }
    if ((Get-FileHash -LiteralPath $backup -Algorithm SHA256).Hash -ne $originalHash) {
        throw '原版备份校验不符，未修改任何文件。请在 Steam 中验证游戏文件完整性。'
    }
    $temporary = "$target.restore.tmp"
    Copy-Item -LiteralPath $backup -Destination $temporary -Force
    Move-Item -LiteralPath $temporary -Destination $target -Force
    if ((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -ne $originalHash) {
        throw '恢复后校验失败，请在 Steam 中验证游戏文件完整性。'
    }
    Write-Host '已恢复为构建 4350587 的原始词库。'
} else {
    Write-Host "当前 resources.assets 的 SHA-256 为 $targetHash"
    throw '当前词库既不是已知原始版本也不是本补丁版本，未修改任何文件。'
}

$regPath = 'HKCU:\Software\Nuclear Games\Reanimation inc'
if (Test-Path -LiteralPath $regPath) {
    Remove-ItemProperty -LiteralPath $regPath -Name 'I2 Language_h3293684300' -ErrorAction SilentlyContinue
}
