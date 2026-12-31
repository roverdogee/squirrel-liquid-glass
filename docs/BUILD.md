# 构建、测试与版本核验

[简体中文](../README.md) · [繁體中文](../README.zh-Hant.md)

## 验证发布包

在 [v1.1.2.1](https://github.com/roverdogee/squirrel-liquid-glass/releases/tag/v1.1.2.1) 下载 PKG 和 `SHA256SUMS-notarized.txt`，放在同一个目录中。进入该目录执行以下命令。最后一条需要 Xcode 命令行工具中的 `stapler`。

```sh
shasum -a 256 -c SHA256SUMS-notarized.txt
pkgutil --check-signature Squirrel-Liquid-Glass-1.1.2.1-universal-notarized.pkg
xcrun stapler validate Squirrel-Liquid-Glass-1.1.2.1-universal-notarized.pkg
```

| 检查项 | 发布包记录 |
| --- | --- |
| SHA-256 | `f1624bc9c4d6405d0f63413d912f4e2f4b1630b51bf118e3d2fec12aaa29cd24` |
| 版本 | `1.1.2.1` |
| 应用标识符 | `im.rime.inputmethod.Squirrel` |
| 架构 | `arm64` 和 `x86_64` |
| 发行签名 | Developer ID Application 和 Developer ID Installer，同一团队 `677H6JJLFN` |
| Apple 公证 | 已通过，票据已装订，可用 `stapler validate` 复核 |

## 从源码构建

请使用装有完整 Xcode 和 macOS 26 或更新 SDK 的 Mac。本版在 Apple Silicon、macOS 27.3.1 和 Xcode 27.0 上构建。运行环境最低为 macOS 13。

```sh
git clone --branch v1.1.2.1 --depth 1 https://github.com/roverdogee/squirrel-liquid-glass.git
cd squirrel-liquid-glass
bash build-glass.sh
bash GlassTests/test.sh
bash GlassTests/panel.sh
```

也可以下载该版本的源码 ZIP，解压后在源码根目录执行最后三行。构建过程无需管理员权限，不安装或注册输入法。测试脚本会在临时目录部署基础方案，面板测试需要已登录的 macOS 图形会话。

- [构建脚本](../build-glass.sh) 在临时目录中核对并解包官方 Squirrel 1.1.2 PKG 与 Sparkle 2.6.2，重新编译鼠须管前端，复用官方发行包内的运行库、插件、命令行工具和基础方案。脚本没有从头编译这些依赖。可设置 `GLASS_CACHE` 为存放这两个原始下载文件的绝对路径。
- 源码树已包含 [librime](../librime) 源文件和头文件，使用该脚本不需要初始化 Git 子模块。官方工程、原版工作流和子模块清单保留作参考，参见 [README.upstream.md](../README.upstream.md) 和 [docs/upstream](upstream)。在应用资源中保留上游原始 README。
- 构建产物为 `out/Squirrel-Liquid-Glass-1.1.2.1-universal.pkg`，应用使用临时签名，PKG 未签名。Developer ID 发行签名和 Apple 公证是独立的发布步骤，因此本地构建的校验值会与发布包不同。
- [功能补丁](../LiquidGlass-1.1.2.1.patch) 已应用于源码，供与[官方基线](https://github.com/rime/squirrel/tree/876adebaf2f612951dcdca8a591de65401222b9a)对照。请勿重复应用。

## 验证范围

已验证双架构构建、安装包签名和票据、基础方案隔离部署、主题参数优先级、第三方配色回退及原生玻璃面板。装订票据后已逐项比对应用和安装脚本。未在 Intel 实机、早期 macOS 或开启 Gatekeeper 的另一台 Mac 上完成安装和注销测试。

<a id="sources"></a>
## 来源、许可与致谢

- [Squirrel 1.1.2](https://github.com/rime/squirrel/releases/tag/1.1.2) 与本项目的修改按 [GPL v3](../LICENSE.txt) 发布。保留[上游作者及致谢](../README.upstream.md)与[本版改动说明](../LIQUID-GLASS-NOTICE.txt)。
- 玻璃视图来自[上游提交 0cd71a6](https://github.com/rime/squirrel/commit/0cd71a6130a5866b0ae6ba0494929ebdc8211194)。主题改编自 Lufs X 的 [macos12_light](https://github.com/LufsX/rime/blob/master/squirrel.yaml)，感谢原作者分享。
- [librime 1.16.0](https://github.com/rime/librime/tree/a251145d3aafa33871824a40bbec04c966bd8b56) · [BSD 许可](../LICENSE-librime.txt)。[Sparkle 2.6.2](https://github.com/sparkle-project/Sparkle/tree/2.6.2) · [MIT 许可](../LICENSE-Sparkle.txt)。
- 随官方安装包提供的 [Lua](https://github.com/hchunhui/librime-lua)、[Octagram](https://github.com/lotem/librime-octagram)、[Predict](https://github.com/rime/librime-predict)、[OpenCC](https://github.com/BYVoid/OpenCC)、基础方案与词典沿用各自的许可。项目链接及相关许可原文见 [THIRD-PARTY-NOTICES.txt](../THIRD-PARTY-NOTICES.txt)。
