# SPDX-License-Identifier: AGPL-3.0-only
[CmdletBinding()]
param(
    [string]$GameData
)

$ErrorActionPreference = 'Stop'
$patchHash    = 'D8D945A4C606CCF38A5A0E15BE354C6ECB17572B4162629DC693401B955DBAC9'
$originalHash = '06BFDC7FA6138C55C6764CB0C053A30FFEF5F6EE94316E158FA65F15EC60325B'
$patch = Join-Path $PSScriptRoot 'resources.assets'

function Find-GameData {
    $roots = [System.Collections.Generic.List[string]]::new()
    $steam = Get-ItemProperty -LiteralPath 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue
    if ($steam -and $steam.SteamPath) {
        $roots.Add(($steam.SteamPath -replace '/', '\'))
    }
    if (${env:ProgramFiles(x86)}) {
        $roots.Add((Join-Path ${env:ProgramFiles(x86)} 'Steam'))
    }
    if ($env:ProgramFiles) {
        $roots.Add((Join-Path $env:ProgramFiles 'Steam'))
    }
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
    throw "找不到游戏词库：$target。请确认 -GameData 指向 Reanimation inc_Data。"
}
if (-not (Test-Path -LiteralPath $patch -PathType Leaf) -or
    (Get-FileHash -LiteralPath $patch -Algorithm SHA256).Hash -ne $patchHash) {
    throw '补丁文件 resources.assets 缺失或校验失败，请重新下载完整仓库。'
}

$targetHash = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash
if ($targetHash -eq $patchHash) {
    Write-Host '中文补丁已经安装，无需重复覆盖。'
} elseif ($targetHash -eq $originalHash) {
    if (Test-Path -LiteralPath $backup -PathType Leaf) {
        if ((Get-FileHash -LiteralPath $backup -Algorithm SHA256).Hash -ne $originalHash) {
            throw "现有备份 $backup 校验不符，已停止，未覆盖任何文件。"
        }
    } else {
        Copy-Item -LiteralPath $target -Destination $backup
    }
    $temporary = "$target.patch.tmp"
    Copy-Item -LiteralPath $patch -Destination $temporary -Force
    Move-Item -LiteralPath $temporary -Destination $target -Force
    if ((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -ne $patchHash) {
        Copy-Item -LiteralPath $backup -Destination $target -Force
        throw '写入后校验失败，已从备份还原原始文件。'
    }
    Write-Host "中文补丁安装成功。原始文件已备份到：$backup"
} else {
    Write-Host "当前 resources.assets 的 SHA-256 为 $targetHash"
    throw '它不是本补丁支持的构建 4350587，也不是本补丁已安装版本。未修改任何文件。'
}

$regPath = 'HKCU:\Software\Nuclear Games\Reanimation inc'
if (-not (Test-Path -LiteralPath $regPath)) {
    New-Item -Path $regPath -Force | Out-Null
}
# Unity PlayerPrefs stores strings as a null-terminated UTF-8 byte array in the registry.
[byte[]]$language = 67,104,105,110,101,115,101,0
New-ItemProperty -LiteralPath $regPath -Name 'I2 Language_h3293684300' -PropertyType Binary -Value $language -Force | Out-Null
Write-Host '已将游戏语言偏好设为简体中文。请重新启动游戏。'
