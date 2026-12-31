# Squirrel Liquid Glass

**简体中文** · [繁體中文](README.zh-Hant.md)　｜　[下载皮肤 ZIP](https://github.com/roverdogee/squirrel-liquid-glass/releases/latest/download/Squirrel-Liquid-Glass.zip) · [版本记录](https://github.com/roverdogee/squirrel-liquid-glass/releases)

为 macOS [鼠须管](https://github.com/rime/squirrel)设计的半透明候选窗。深蓝色标出当前候选词，背景随桌面透出柔和的颜色。竖排留出阅读间距，横排适合在一行内选词。浅色和深色跟随系统切换。

## 金门大桥 · 真机预览

点击下方的「浅色实拍」或「深色实拍」在本页查看。两张图使用相同的背景和窗口位置，便于对比。

<details name="glass-appearance" open>
<summary><strong>浅色实拍</strong></summary>
<picture><img src="assets/preview.png" width="100%" alt="金门大桥日落背景上的浅色鼠须管候选窗，左侧竖排，右侧横排"></picture>
</details>
<details name="glass-appearance">
<summary><strong>深色实拍</strong></summary>
<picture><img src="assets/preview-dark.png" width="100%" alt="金门大桥日落背景上的深色鼠须管候选窗，左侧竖排，右侧横排"></picture>
</details>

带序号的候选窗展示皮肤效果，上方搜索框属于演示程序。截图在 macOS 27.3.1 上使用官方鼠须管 1.1.2 候选窗源码和示例词拍摄。为方便看清细节，测试窗口按 2.5 倍尺寸显示，截图为 3072 × 1200 像素。安装后的字号和间距保持原值，每次显示所选的一种布局。

## 安装

已安装鼠须管即可使用，无需更换输入方案或词库。

1. [下载 Squirrel-Liquid-Glass.zip](https://github.com/roverdogee/squirrel-liquid-glass/releases/latest/download/Squirrel-Liquid-Glass.zip)，解压后保留整个文件夹。
2. 双击 `1-竖排.command` 或 `2-横排.command`。首次安装任选一种，以后用同一组文件切换。
3. 脚本会通知鼠须管重新部署。若外观没有变化，在输入法菜单里选择「重新部署」，再开始一次新输入。

| 双击文件 | 效果 |
| --- | --- |
| `1-竖排.command` | 逐行显示候选词，行距为 8 |
| `2-横排.command` | 在一行内排列候选词 |
| `3-还原.command` | 移除脚本安装的主题，恢复之前的皮肤选择 |

脚本使用系统自带的 zsh 和 Ruby，离线运行，适用于默认目录 `~/Library/Rime`。如果没有系统 Ruby 或使用自定义目录，请[手动安装](#手动安装)。

### 双击 .command 需要设置权限吗？

**通常不用。** 发布包里的三个脚本都带有执行权限。用访达解压后即可双击。脚本本身不需要管理员权限、`sudo` 或「完全磁盘访问权限」。

- **终端请求访问「下载」文件夹**。若你从这里运行脚本，可允许终端读取该文件夹。也可以改为手动安装。
- **提示没有执行权限**。部分解压工具会丢失[可执行标记](https://support.apple.com/zh-cn/guide/terminal/apdd100908f-06b3-4e63-8a87-32e71241bab4/mac)。在「终端」输入 `cd` 加一个空格，将解压后的 `Squirrel-Liquid-Glass` 文件夹拖入窗口并按回车。再执行下面这行命令，然后重新双击脚本。

  ```sh
  chmod u+x ./1-竖排.command ./2-横排.command ./3-还原.command
  ```

- **提示无法验证开发者**。这是 macOS 的安全检查，`chmod` 无法解决。可直接[手动安装](#手动安装)。如果已核实来源并信任脚本，可按 [Apple 的说明](https://support.apple.com/zh-cn/102445)，在尝试打开后前往「系统设置 → 隐私与安全性」，若出现「仍要打开」，仅为这个脚本确认。若系统提示文件已损坏或含恶意软件，请停止运行。

## 原配置如何保留

- 首次安装会将已有的 `squirrel.custom.yaml` 备份到 `~/Library/Application Support/Squirrel Liquid Glass/Backups/`。
- 安装工具在原文件的 `patch:` 下插入带标记的区块，保留原有配色、应用设置、菜单栏和快捷键。输入方案、词库、学习记录均不改动。
- 还原时会保留你在主题区块外的后续修改。如果原先没有配置文件且没有新增内容，脚本会移除它创建的文件。
- 遇到软链接、非空行内映射、重名主题或手动修改过的主题区块，脚本会停止。此时请手动合并，避免覆盖已有设置。

## 手动安装

在鼠须管菜单中打开「用户设定」所在的 Rime 目录。修改后选择「重新部署」。

**没有 `squirrel.custom.yaml` 时**，复制压缩包中的[同名文件](squirrel.custom.yaml)即可，默认竖排。

**已有该文件时**，先备份。将本项目文件中四个以 `preset_color_schemes/squirrel_glass_` 开头的配色块复制到现有的 `patch:` 下。按需要设置以下两项。若已有同名键，修改原值，避免重复添加 `patch:` 或同名键。

```yaml
patch:
  style/color_scheme: squirrel_glass_vertical
  style/color_scheme_dark: squirrel_glass_vertical_dark
```

改为横排时，将两处 `vertical` 都换成 `horizontal`。手动安装后，可通过恢复原文件卸载主题。请勿编辑 `build/` 内的生成文件。

## 兼容性与来源

- 已用[官方鼠须管 1.1.2](https://github.com/rime/squirrel/releases/tag/1.1.2) 随附的 librime 1.16.0 验证部署。Liquid Glass 是主题名称。该版本通过[系统毛玻璃材质](https://github.com/rime/squirrel/blob/1.1.2/sources/SquirrelPanel.swift#L36-L53)实现背景模糊，折射和描边效果受鼠须管版本、壁纸及系统「降低透明度」设置影响。
- 基于 Lufs X 的 [macos12_light](https://github.com/LufsX/rime/blob/master/squirrel.yaml) 改编，调整了选中色、背景、字号、圆角与间距，并增加横竖排和深色配色。
- 本项目为独立社区主题。皮肤配置及脚本按 [GPLv3](LICENSE) 发布。截图中的 macOS 系统界面及壁纸归原权利人所有。
