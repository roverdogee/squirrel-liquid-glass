# 鼠须管 Liquid Glass

**简体中文** · [繁體中文](README.zh-Hant.md)　｜　[下载 1.1.2.2 预发布版 PKG](https://github.com/roverdogee/squirrel-liquid-glass/releases/download/v1.1.2.2/Squirrel-Liquid-Glass-1.1.2.2-universal-signed.pkg) · [更新日志](CHANGELOG.md) · [校验与构建](docs/BUILD.md)

基于 [Rime 鼠须管 1.1.2](https://github.com/rime/squirrel/releases/tag/1.1.2) 的 macOS 输入法社区版。候选窗在 macOS 26 及以上使用原生 Liquid Glass。玻璃背景、蓝色选中区和文字分开绘制，调低背景不透明度也能看清候选字。

**macOS 13 及以上** · Apple Silicon 与 Intel 通用 · 预发布版 · 已使用 Developer ID 签名，**尚未提交 Apple 公证**

> [!WARNING]
> macOS 可能会阻止从网上下载的未公证安装包。日常使用可选择[已公证的 1.1.2.1](https://github.com/roverdogee/squirrel-liquid-glass/releases/tag/v1.1.2.1)，该版本没有首次备份和菜单恢复功能。[Apple 的安装安全说明](https://support.apple.com/zh-cn/102445)

**1.1.2.2 新增首次备份和一键恢复。** 每个 macOS 账户第一次启动输入法时，会先备份已有的皮肤文件，再显示玻璃候选窗。沿用你的输入方案、词库和快捷键。想换回原来的外观，点鼠须管菜单里的 **「恢复原有皮肤」**。

[安装与升级](#安装与升级) · [备份了什么](#备份了什么) · [如何恢复](#如何恢复) · [横竖排与透明度](#切换布局与调整玻璃)

![浅色模式下，金门大桥落日映在海上。左侧竖排显示「海上生明月」，右侧横排显示「天涯共此時」。](assets/golden-gate-light.png)

![深色模式下，月光和桥灯映在金门海峡，候选窗使用深色玻璃和蓝色选中底。](assets/golden-gate-dark.png)

<details>
<summary>展开对比同一张日落壁纸下的深色效果</summary>

![同一落日背景上的深色候选窗，便于和第一张图比较。](assets/golden-gate-dusk.png)

</details>

截图来自 macOS 27.3.1，分辨率为 3024 × 1234。演示程序使用本版候选窗源码和安装包内的配色，将字号与间距放大约 2.5 倍，左右并排展示两种布局。搜索框和示例词用于演示，实际输入时只显示一种布局。macOS 13–15 使用系统毛玻璃，效果会随壁纸和「降低透明度」设置变化。

## 安装与升级

> [!IMPORTANT]
> 这是完整的输入法客户端。安装会替换 `/Library/Input Methods/Squirrel.app`，无法与官方版并排安装。**自动备份只包含皮肤相关文件。** 如果需要回退整个程序或词库，请事先另存原 App 和 `~/Library/Rime/`。

1. 保存正在编辑的文档，结束当前输入。[下载 PKG](https://github.com/roverdogee/squirrel-liquid-glass/releases/download/v1.1.2.2/Squirrel-Liquid-Glass-1.1.2.2-universal-signed.pkg)，双击后按系统提示安装。无需下载源码、解压到指定目录或运行旧版换肤脚本。
2. 安装后注销 macOS 并重新登录，让系统刷新输入源和菜单栏。如果没有看到「鼠须管」，在「系统设置 → 键盘 → 文本输入 → 编辑」中添加它。
3. 切换到鼠须管，打开任意文本框，用原有输入方案打字，无需先移走 `squirrel.custom.yaml`。

### 改了哪些，保留了哪些

| 项目 | 安装或升级后的行为 |
| --- | --- |
| 候选窗 | 每个账户首次启动时，默认采用随系统切换深浅色的竖排玻璃外观。已使用本项目内置横排或竖排且深色配色匹配或未指定时，沿用原布局。 |
| 自定义设置 | 自动换肤只在内存中应用配色，原有 YAML、按应用设置和快捷键留在原处。部署时优先使用用户目录中与内置文件同名的 `default.yaml`、`squirrel.yaml` 和 `*.schema.yaml`。 |
| 方案、词典和模型 | 继续使用 `~/Library/Rime/` 下已有的方案、词库、学习记录和模型。安装包保留官方基础方案、词典与插件，不附带白霜拼音、万象模型或任何个人词库。 |
| 输入法引擎 | 与本项目公开版 1.1.2.1 相同，沿用官方鼠须管 1.1.2 的 librime 1.16.0。若原来使用其他自编译版，引擎和随 App 安装的插件也会随程序一起更换。 |

Rime 仍会正常更新 `build/` 缓存、`installation.yaml`、`user.yaml` 和用户词库中的学习记录。

## 备份了什么

在访达按 **⇧⌘G**，粘贴下面的路径并回车。

```text
~/Library/Application Support/Squirrel Liquid Glass/FirstLaunch/
```

首次正常启动时，鼠须管从 `~/Library/Rime/` 复制下列**已经存在**的文件，保留相对路径。备份成功后，重启、重新部署和覆盖安装都不会刷新这份备份。

| 文件 | 用途 |
| --- | --- |
| `squirrel.custom.yaml` | 原有的鼠须管自定义设置，可能包含配色、字体和应用选项。 |
| `squirrel.yaml` | 自行放入用户目录的完整配置。多数用户没有这个文件。 |
| `build/squirrel.yaml` | 当时部署生成的配置，只供比对。 |

新用户可能没有任何旧文件。备份不包含原程序、其他方案、用户词库或语言模型。请保留备份目录及上级目录中的隐藏校验与状态文件。遇到符号链接、权限异常或校验失败，程序会跳过自动换肤。

## 如何恢复

**只想换回原来的外观**　从菜单栏打开鼠须管，选择 **「恢复原有皮肤」**。程序会立即停止自动换肤，重新读取你当前的配置，以后启动也不会再次强制切换。它不会把旧文件写回，因此你在安装后调整的快捷键和应用设置仍然保留。

**菜单里没有这一项**　该选项仅在自动换肤生效时出现。若本来就在使用内置配色、已经恢复过，或已自行更换配色并重新部署，请直接按下节修改配色。全新安装且没有原皮肤时，默认外观仍是 Liquid Glass。

**要找回备份时的设置**　先另存现在的配置，再将备份中的 `squirrel.custom.yaml` 或 `squirrel.yaml` 与 `~/Library/Rime/` 下的同名文件对照，合并需要的设置。若菜单中仍有「恢复原有皮肤」，先点它，再选择「重新部署」。不要把 `build/squirrel.yaml` 当作源文件复制回去，也无需覆盖用户词库。

**要换回原程序**　重新安装[官方鼠须管](https://github.com/rime/squirrel/releases)或原来使用的版本，注销后重新登录。若曾手动指定本项目的配色，请恢复原来的配色键并重新部署。保留现在的用户词库，以免丢失新学的词。

## 切换布局与调整玻璃

下面是横排示例。将设置合并到 `~/Library/Rime/squirrel.custom.yaml`，保存后在鼠须管菜单选择「重新部署」。已有 `patch:` 时，只更新其中对应的键。手动更换配色名后，程序会尊重你的选择，不再自动换肤。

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

- `glass_alpha` 控制玻璃层不透明度，范围 0 到 1，默认 0.91。数值越小越透明，设为 0 仍会保留配色的背景底色。
- `border_line_width` 控制描边，默认 0.4 pt，设为 0 可关闭。自定义配色需要定义 `border_color`。
- 若要单独调整预设，先退出自动换肤，明确选好上表中的配色，再在 `patch:` 下添加对应参数。例如 `preset_color_schemes/squirrel_glass_vertical/line_spacing: 10` 只会增加浅色竖排的行距。

若用户目录中有完整的旧版 `squirrel.yaml`，手动切换前请确认它包含所选配色。缺少时可从 [data/squirrel.yaml](data/squirrel.yaml) 的 `preset_color_schemes` 中合并对应的深浅色定义。不要编辑 `build/` 中的生成文件。

## 源码与更新

[本版改动](CHANGELOG.md) · [构建和测试](docs/BUILD.md) · [上游说明](README.upstream.md)

| 文件 | 主要改动 |
| --- | --- |
| [GlassFirstLaunch.swift](sources/GlassFirstLaunch.swift) | 首次备份与校验、记住恢复选择、保护同名用户配置 |
| [SquirrelConfig.swift](sources/SquirrelConfig.swift) 与 [SquirrelApplicationDelegate.swift](sources/SquirrelApplicationDelegate.swift) | 在内存中应用玻璃配色，按需重载原配置 |
| [SquirrelInputController.swift](sources/SquirrelInputController.swift) | 在输入法菜单提供恢复入口 |
| [SquirrelPanel.swift](sources/SquirrelPanel.swift) 与 [SquirrelTheme.swift](sources/SquirrelTheme.swift) | 绘制玻璃背景、选中区和文字，读取布局与透明度 |
| [postinstall](scripts/postinstall) 与 [InputSource.swift](sources/InputSource.swift) | 在当前登录用户的会话中按实际应用路径注册输入源 |

本版沿用官方 Sparkle 更新源。安装上游更新可能会换回官方版。要保留本项目的功能，请从[本仓库的 Releases](https://github.com/roverdogee/squirrel-liquid-glass/releases) 获取后续版本。

## 致谢与许可

感谢 [Rime](https://rime.im/) 和[鼠须管](https://github.com/rime/squirrel)开发者。原生玻璃视图移植自[鼠须管上游提交 0cd71a6](https://github.com/rime/squirrel/commit/0cd71a6130a5866b0ae6ba0494929ebdc8211194)。

特别感谢 **[Lufs X](https://github.com/LufsX)** 分享 [macos12_light 原作](https://github.com/LufsX/rime/blob/master/squirrel.yaml)。本项目以这套皮肤为基础，调整了选中色、背景、圆角、字号和间距，并补充横竖排与深色配色。

本项目为独立社区构建，按 [GPL v3](LICENSE.txt) 发布。各项依赖与数据保留原有许可，详见[来源与许可说明](docs/BUILD.md#sources)。截图中的 macOS 界面与金门大桥壁纸归原权利人所有。
