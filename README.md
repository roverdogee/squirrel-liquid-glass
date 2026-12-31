# 鼠须管 Liquid Glass

**简体中文** · [繁體中文](README.zh-Hant.md)　｜　[下载 1.1.2.1 安装包](https://github.com/roverdogee/squirrel-liquid-glass/releases/download/v1.1.2.1/Squirrel-Liquid-Glass-1.1.2.1-universal-notarized.pkg) · [版本说明与校验值](https://github.com/roverdogee/squirrel-liquid-glass/releases/tag/v1.1.2.1)

基于 [Rime 鼠须管 1.1.2](https://github.com/rime/squirrel/releases/tag/1.1.2) 的 macOS 输入法社区版。候选窗在 macOS 26 及以上使用原生 Liquid Glass，背景透出桌面的颜色。文字和蓝色选中区域单独绘制，调低玻璃层的不透明度时，候选字仍然清晰。

**macOS 13 及以上** · Apple Silicon 与 Intel 通用 · 已通过 Developer ID 签名和 Apple 公证

![浅色模式下，金门大桥落日映在海上。左侧竖排显示「海上生明月」，右侧横排显示「天涯共此時」。](assets/golden-gate-light.png)

![深色模式下，月光和桥灯映在金门海峡，候选窗使用深色玻璃和蓝色选中底。](assets/golden-gate-dark.png)

<details>
<summary>展开对比同一张日落壁纸下的深色效果</summary>

![同一落日背景上的深色候选窗，便于和第一张图比较。](assets/golden-gate-dusk.png)

</details>

截图来自 macOS 27.3.1，分辨率为 3024 × 1234。演示程序使用本版候选窗源码和安装包内的配色，将字号与间距放大约 2.5 倍，左右并排展示两种布局。搜索框和示例词用于演示，实际输入时只显示一种布局。macOS 13–15 使用系统毛玻璃，效果会随壁纸和「降低透明度」设置变化。

## 安装与升级

> [!IMPORTANT]
> 这是完整的输入法安装包。它与官方鼠须管使用相同的应用标识符和安装路径，**会替换原有鼠须管，安装后需要注销**。请先保存正在编辑的文档。

1. **已有鼠须管**的用户请先备份 `~/Library/Rime` 和 `/Library/Input Methods/Squirrel.app`。首次安装可跳过备份。
2. [下载已公证的 PKG](https://github.com/roverdogee/squirrel-liquid-glass/releases/download/v1.1.2.1/Squirrel-Liquid-Glass-1.1.2.1-universal-notarized.pkg)，双击运行，按系统提示授权安装，注销后重新登录。无需解压源码或运行旧版皮肤脚本。
3. 在菜单栏选择「鼠须管」。若列表中没有它，在「系统设置 → 键盘 → 文本输入 → 编辑」中添加鼠须管。

安装包保留官方基础方案、词典和插件。已有用户继续使用原来的 Rime 目录。安装包不附带白霜、万象、个人词库或学习记录。

**从旧版皮肤升级**时，旧的 `squirrel.custom.yaml` 可能覆盖内置配色。先备份该文件。若之前用旧版 ZIP 安装，且仍保留原文件夹，可以在升级前运行其中的 `3-还原.command`。若需手动合并，请只处理旧主题的配色和布局键，保留自己的应用设置与快捷键。

## 切换布局与调整玻璃

默认竖排，深浅色跟随系统。想改成横排，在 `~/Library/Rime/squirrel.custom.yaml` 中加入下面的设置，然后在输入法菜单选择「重新部署」。如果已经有 `patch:`，请合并其中的键，避免重复。

```yaml
patch:
  style/color_scheme: squirrel_glass_horizontal
  style/color_scheme_dark: squirrel_glass_horizontal_dark
  style/glass_alpha: 0.91
  style/border_line_width: 0.4
```

| 布局 | 浅色配色 | 深色配色 | 默认行距 |
| --- | --- | --- | --- |
| 竖排 | `squirrel_glass_vertical` | `squirrel_glass_vertical_dark` | 8 |
| 横排 | `squirrel_glass_horizontal` | `squirrel_glass_horizontal_dark` | 1 |

- **玻璃层**　`glass_alpha` 取值为 0 到 1，默认 0.91。值越小，玻璃层越透明。设为 0 时，配色中的背景底色仍然保留。
- **描边**　`border_line_width` 默认为 0.4 pt，设为 0 可关闭。自定义配色需定义 `border_color`。
- **单独调某一款配色**　配色内的参数优先于 `style`。例如，在 `patch:` 下添加 `preset_color_schemes/squirrel_glass_vertical/line_spacing: 10`，只增加浅色竖排的行距。

所有内置配色都在 [data/squirrel.yaml](data/squirrel.yaml)。请修改自己的 `squirrel.custom.yaml`，重新部署会覆盖 `build/` 下的生成文件。

## 更新与恢复

本版沿用官方 Sparkle 更新源。安装上游更新可能会换回官方版。要保留本项目的改动，请从[本仓库的 Release](https://github.com/roverdogee/squirrel-liquid-glass/releases) 获取后续版本。

要恢复官方版，请重新安装[官方鼠须管](https://github.com/rime/squirrel/releases)，恢复备份的皮肤设置并重新部署。请保留现有用户词库，以免丢失安装后新学的词。

## 源码与验证

[构建和测试](docs/BUILD.md) · [相对官方 1.1.2 的功能补丁](LiquidGlass-1.1.2.1.patch) · [上游说明](README.upstream.md)

| 文件 | 主要改动 |
| --- | --- |
| [SquirrelPanel.swift](sources/SquirrelPanel.swift) | 接入原生玻璃背景，将背景、候选区域和文字分层 |
| [SquirrelTheme.swift](sources/SquirrelTheme.swift) | 读取不透明度、描边宽度与深浅色配色，保留第三方皮肤的默认行为 |
| [squirrel.yaml](data/squirrel.yaml) | 提供竖排、横排各两套深浅色配色 |
| [project.pbxproj](Squirrel.xcodeproj/project.pbxproj) | 将版本号设为 1.1.2.1 |

## 致谢与许可

感谢 [Rime](https://rime.im/) 和[鼠须管](https://github.com/rime/squirrel)开发者。原生玻璃视图移植自[鼠须管上游提交 0cd71a6](https://github.com/rime/squirrel/commit/0cd71a6130a5866b0ae6ba0494929ebdc8211194)。

特别感谢 **[Lufs X](https://github.com/LufsX)** 分享 [macos12_light 原作](https://github.com/LufsX/rime/blob/master/squirrel.yaml)。本项目以这套皮肤为基础，调整了选中色、背景、圆角、字号和间距，并补充横竖排与深色配色。

本项目为独立社区构建，按 [GPL v3](LICENSE.txt) 发布。各项依赖与数据保留原有许可，详见[来源与许可说明](docs/BUILD.md#sources)。截图中的 macOS 界面与金门大桥壁纸归原权利人所有。
