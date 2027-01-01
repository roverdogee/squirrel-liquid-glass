# 鼠须管 Liquid Glass

**简体中文** · [繁體中文](README.zh-Hant.md)　｜　[下载 1.1.2.2 正式版](https://github.com/roverdogee/squirrel-liquid-glass/releases/download/v1.1.2.2/Squirrel-Liquid-Glass-1.1.2.2-universal-notarized.pkg) · [更新日志](CHANGELOG.md) · [校验与构建](docs/BUILD.md)

基于 [官方鼠须管 1.1.2](https://github.com/rime/squirrel/releases/tag/1.1.2) 的 macOS 输入法社区版，在 macOS 26 及以上使用原生 Liquid Glass。候选窗支持横排和竖排，深浅色跟随系统。玻璃背景、蓝色选中区和文字分开绘制，调低背景不透明度也能看清候选字。

**macOS 13 及以上** · Apple Silicon 与 Intel 通用 · 已使用 Developer ID 签名并通过 Apple 公证

## 从官方版直接升级

**官方鼠须管 1.1.2 可以直接升级到 1.1.2.2，无需先卸载。** 新版替换鼠须管程序，沿用 `~/Library/Rime/` 里的配置和词库。原有皮肤文件也会保留，候选窗默认换成竖排玻璃外观。

| 项目 | 升级后的变化 | 需要做什么 |
| --- | --- | --- |
| 输入方案、快捷键、各应用的设置 | **保留**。继续读取原有配置文件。 | 无需搬动或合并 YAML 文件。 |
| 个人词库和学习记录 | **保留**。继续使用原来的 `*.userdb`。 | 无需导出或重新导入。 |
| 自行安装的词典和模型 | **保留**。用户目录里的白霜拼音、万象模型等继续沿用。 | 无需重新下载。本安装包不含白霜或万象。 |
| 自定义皮肤 | **文件保留，外观切换**。首次启动时先备份皮肤配置，再应用玻璃配色。 | 想换回来时，从菜单选择[「恢复原有皮肤」](#原来用的是自定义皮肤)。 |
| 官方默认皮肤 | **改用玻璃外观**。原生配色 `native` 仍可选。 | 若没有恢复菜单，可[手动选回原生配色](#原来用的是官方默认皮肤)。 |
| 鼠须管程序 | **替换** `/Library/Input Methods/Squirrel.app`，不能与官方版并排安装。 | 若曾手动把词典、插件或皮肤放进 App 内，请提前另存。 |

> [!IMPORTANT]
> **自动备份只包含皮肤相关文件。** 如需完整回退，请在安装前将原 App 和整个 `~/Library/Rime/` 另存到其他位置。

[效果预览](#候选窗效果) · [安装步骤](#安装与升级) · [备份位置](#备份了什么) · [恢复皮肤或程序](#如何恢复) · [横竖排与透明度](#切换布局与调整玻璃)

## 候选窗效果

![浅色模式下，金门大桥落日映在海上。左侧竖排显示「海上生明月」，右侧横排显示「天涯共此時」。](assets/golden-gate-light.png)

![深色模式下，月光和桥灯映在金门海峡，候选窗使用深色玻璃和蓝色选中底。](assets/golden-gate-dark.png)

<details>
<summary>展开对比同一张日落壁纸下的深色效果</summary>

![同一落日背景上的深色候选窗，便于和第一张图比较。](assets/golden-gate-dusk.png)

</details>

macOS 13–15 使用系统毛玻璃。截图来自 macOS 27.3.1，使用本项目的候选窗代码和内置配色。为方便对比，演示画面将两种布局并排显示，字号与间距放大约 2.5 倍。实际输入时只显示一种布局。

## 安装与升级

1. 保存正在编辑的文档，结束当前输入。[下载已公证的 PKG](https://github.com/roverdogee/squirrel-liquid-glass/releases/download/v1.1.2.2/Squirrel-Liquid-Glass-1.1.2.2-universal-notarized.pkg)，双击并按系统提示安装。无需下载源码或运行旧版换肤脚本，也不必移走 `squirrel.custom.yaml`。
2. 注销 macOS 并重新登录，让系统刷新输入源和菜单栏。若找不到「鼠须管」，在「系统设置 → 键盘 → 文本输入 → 编辑」中添加。
3. 切换到鼠须管，在文本框中输入。已有用户可继续使用原来的方案。首次安装的用户可先使用随包提供的官方基础方案。

<details>
<summary>升级时哪些文件仍会更新？</summary>

Rime 会正常更新 `build/` 缓存、`installation.yaml`、`user.yaml` 和词库中的学习记录。部署时，用户目录中的 `default.yaml`、`squirrel.yaml` 和 `*.schema.yaml` 优先于同名内置文件。

本版沿用官方鼠须管 1.1.2 的 librime 1.16.0、基础词典和插件。如果你使用的是其他自编译版，随 App 安装的引擎和插件也会一起更换。

</details>

## 备份了什么

在访达按 **⇧⌘G**，粘贴下面的路径并回车。

```text
~/Library/Application Support/Squirrel Liquid Glass/FirstLaunch/
```

每个 macOS 账户首次正常启动时，鼠须管从 `~/Library/Rime/` 复制下列**已经存在**的文件，保留相对路径。重启、重新部署或覆盖安装都不会改写这份首次备份。

| 文件 | 用途 |
| --- | --- |
| `squirrel.custom.yaml` | 原有的鼠须管自定义设置，可能包含配色、字体和应用选项。 |
| `squirrel.yaml` | 自行放入用户目录的完整配置。多数用户没有这个文件。 |
| `build/squirrel.yaml` | 当时部署生成的配置，只供比对。 |

没有旧配置时，备份目录中可能没有 YAML 文件。皮肤引用的其他文件需另行备份。请保留此目录和上级目录中的隐藏文件，它们用于校验备份和记录换肤状态。遇到符号链接、权限异常或校验失败时，程序会跳过自动换肤。

## 如何恢复

### 原来用的是自定义皮肤

打开菜单栏的鼠须管菜单，选择 **「恢复原有皮肤」**。鼠须管会停止自动换肤，立即按你当前的配置显示。它不会用旧备份覆盖现有文件，安装后改过的快捷键和应用设置也会保留。

这个菜单项只在自动换肤生效时出现。恢复后，再次启动不会强制切回玻璃配色。

### 原来用的是官方默认皮肤

如果菜单里有「恢复原有皮肤」，可以先试这个选项。若没有该项，或重新部署后仍显示玻璃外观，请在 `~/Library/Rime/squirrel.custom.yaml` 中指定官方的 `native` 配色，然后从菜单选择「重新部署」。

```yaml
patch:
  style/color_scheme: native
  style/color_scheme_dark: native
```

若文件中已有 `patch:`，只需在该段内添加或修改这两项配色设置。没有这个文件时，可以新建并粘贴完整示例。

### 要找回备份时的设置或换回官方程序

- **找回旧设置**　先另存当前配置，再对照[首次备份](#备份了什么)中的 `squirrel.custom.yaml` 或 `squirrel.yaml`，把需要的设置合并回用户目录下的同名文件。若有「恢复原有皮肤」，先点它，再选「重新部署」。`build/squirrel.yaml` 只供比对。
- **换回官方程序**　重新安装[官方鼠须管](https://github.com/rime/squirrel/releases)，注销后重新登录。若曾手动指定本项目的配色，请改回原来的配色并重新部署。保留现有用户词库，以免丢失升级后新学的词。

## 切换布局与调整玻璃

如果已经在用本项目内置的横排或竖排配色，且深色配色与之匹配或留空，升级后会沿用原布局。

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

<details>
<summary>查看主要源码改动</summary>

| 文件 | 主要改动 |
| --- | --- |
| [GlassFirstLaunch.swift](sources/GlassFirstLaunch.swift) | 首次备份与校验、记住恢复选择、保护同名用户配置 |
| [SquirrelConfig.swift](sources/SquirrelConfig.swift) 与 [SquirrelApplicationDelegate.swift](sources/SquirrelApplicationDelegate.swift) | 在内存中应用玻璃配色，按需重载原配置 |
| [SquirrelInputController.swift](sources/SquirrelInputController.swift) | 在输入法菜单提供恢复入口 |
| [SquirrelPanel.swift](sources/SquirrelPanel.swift) 与 [SquirrelTheme.swift](sources/SquirrelTheme.swift) | 绘制玻璃背景、选中区和文字，读取布局与透明度 |
| [postinstall](scripts/postinstall) 与 [InputSource.swift](sources/InputSource.swift) | 在当前登录用户的会话中按实际应用路径注册输入源 |

</details>

本版沿用官方 Sparkle 更新源。安装上游更新可能会换回官方版。要保留本项目的功能，请从[本仓库的 Releases](https://github.com/roverdogee/squirrel-liquid-glass/releases) 获取后续版本。

## 致谢与许可

感谢 [Rime](https://rime.im/) 和[鼠须管](https://github.com/rime/squirrel)开发者。原生玻璃视图移植自鼠须管上游的 [PR #1141](https://github.com/rime/squirrel/pull/1141)（[提交 88dad5d](https://github.com/rime/squirrel/commit/88dad5d1b9453228185a17011f8d7c95819a60a6)）。

特别感谢 **[Lufs X](https://github.com/LufsX)** 分享 [macos12_light 原作](https://github.com/LufsX/rime/blob/master/squirrel.yaml)。本项目以这套皮肤为基础，调整了选中色、背景、圆角、字号和间距，并补充横竖排与深色配色。

本项目为独立社区构建，按 [GPL v3](LICENSE.txt) 发布。各项依赖与数据保留原有许可，详见[来源与许可说明](docs/BUILD.md#sources)。截图中的 macOS 界面与金门大桥壁纸归原权利人所有。
