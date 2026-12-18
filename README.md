# Reanimation Inc. Steam PC 简体中文补丁

《Reanimation Inc.》Steam PC 版的**非官方简体中文汉化补丁**，适用于游戏构建 `4350587`。

补丁为 PC 版现有的 **514 条界面与教学术语**提供简体中文，包括主菜单、车库、课程、考试、药物与处置名称、病情摘要，并针对旧版 Unity 文本框处理了中文折行。译文经过医学术语、错位文本和表达多轮校订，但仍是爱好者汉化，不代表开发者官方本地化。

![车库与中文主菜单](docs/preview-menu.png)

<details>
<summary>更多实机预览</summary>

![中文启动提示](docs/preview-notice.png)

![中文语言页](docs/preview-language.png)

</details>

## 成品内容

| 文件 | 说明 |
| --- | --- |
| `resources.assets` | 已写入简体中文的 PC 词库，是安装脚本使用的成品 |
| `安装或修复中文补丁.ps1` | 自动查找 Steam 游戏目录、校验版本、备份原文件并安装 |
| `恢复英文原版.ps1` | 从安装时生成的原版备份还原词库 |
| `设为简体中文.ps1` | 把游戏语言偏好重新设为中文 |
| `恢复语言自动选择.ps1` | 清除已保存的语言偏好，让游戏跟随系统语言 |
| `LICENSE` | GNU Affero General Public License v3.0 |

本仓库不包含游戏程序、Steam 安装器或原始词库备份。`resources.assets` 是为本地化而修改的词库成品，其余语言、贴图、音频等游戏资源仍来自原版。

## 安装

1. 完全退出游戏及 Steam 中可能正在运行的该游戏进程。
2. 下载本仓库（GitHub 页面 **Code → Download ZIP**）并完整解压。
3. 在解压目录打开 PowerShell，运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\安装或修复中文补丁.ps1
```

脚本会自动查找常见位置的 Steam 库。若游戏在自定义目录，可显式指定：

```powershell
.\安装或修复中文补丁.ps1 -GameData 'D:\SteamLibrary\steamapps\common\Reanimation Inc\Reanimation inc_Data'
```

安装时脚本会：

- 核对原始词库是否为受支持的构建 `4350587`；
- 把原文件备份为游戏目录中的 `resources.assets.original`；
- 安装经过校验的中文 `resources.assets`；
- 将当前用户的游戏语言偏好设为 `Chinese`。

安装后正常启动游戏即可。补丁只替换 `Reanimation inc_Data\resources.assets` 并写入当前用户的游戏语言偏好，不修改 `.exe`。

## 语言与恢复

PC 原版的“语言”页面只有原来的 11 个国旗按钮，没有单独增加中国国旗。补丁通过游戏自身的语言偏好选择中文。若误点了其他旗帜，先退出游戏，再运行：

```powershell
.\设为简体中文.ps1
```

恢复英文原版：

```powershell
.\恢复英文原版.ps1
```

恢复脚本需要安装时生成的原版备份。如果备份丢失，可在 Steam 中右键游戏 → 属性 → 已安装文件 → **验证游戏文件的完整性**。

## 兼容性与注意事项

- 仅针对 Steam PC 构建 `4350587` 制作；安装脚本通过 SHA-256 识别原始版和补丁版，遇到其他版本会停止，不会覆盖未知文件。
- Steam 更新游戏后可能覆盖词库，届时可重新运行安装脚本；如果游戏构建已经变化，脚本会拒绝安装，需等待补丁适配。
- 本补丁不是官方产品，与 Dmitrii Lomakin / Nuclear Games 没有关联或背书关系。
- 游戏自身包含简化甚至不严谨的医学描述，部分中文句子也可能仍有生硬之处。游戏内医学内容仅供游戏体验，不能用于现实诊断、用药或急救。

## 校验值

成品 `resources.assets`：

```text
SHA-256  d8d945a4c606ccf38a5a0e15be354c6ecb17572b4162629dc693401b955dbac9
Size     1,481,320 bytes
```

对应原始构建词库：

```text
SHA-256  06bfdc7fa6138c55c6764cb0c053a30ffef5f6ee94316e158fa65f15ec60325b
Size     1,445,600 bytes
```

## 许可证

本项目的原创安装脚本、文档及本项目作出的翻译与修改贡献，按 **GNU Affero General Public License v3.0 only** 发布，完整条款见 [LICENSE](LICENSE)。

《Reanimation Inc.》的名称、游戏程序、原始资源及其权利仍归原开发者与相关权利人所有。本许可证不改变游戏本体及原始素材的版权归属；分发含游戏派生资源的成品前，请自行确认原权利人的条款和适用法律。
