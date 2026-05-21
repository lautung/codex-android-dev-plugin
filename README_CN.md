# Android Dev Codex 插件

Android Dev 是一个面向 Windows Android 开发的 Codex 插件。它打包了官方 Android agent skills，并提供 PowerShell 辅助脚本，用于安装、校验和刷新 Android CLI。

官方来源：

- Android Agent tools: https://developer.android.google.cn/tools/agents
- Android CLI: https://developer.android.google.cn/tools/agents/android-cli
- Android skills: https://developer.android.com/tools/agents/android-skills
- Skills 源仓库: https://github.com/android/skills

## 在 Codex 中安装

使用这个 GitHub 仓库作为插件来源：

```text
https://github.com/lautung/codex-android-dev-plugin
```

仓库根目录就是插件根目录，并且包含 `.codex-plugin/plugin.json`。

## Android CLI

打包的 `android-cli` skill 需要系统 PATH 中存在 `android` 命令。

校验 CLI：

```powershell
.\scripts\verify-android-cli.ps1
```

如果缺少 CLI，可以手动运行安装脚本：

```powershell
.\scripts\install-android-cli.ps1
```

安装脚本使用 Google 官方 Windows 下载地址，并且只会在你主动执行时运行。

## 打包的 Skills

这个插件打包了 `android skills list` 暴露的 Android skills 快照：

- `adaptive`
- `agp-9-upgrade`
- `android-cli`
- `appfunctions`
- `camera1-to-camerax`
- `display-glasses-with-jetpack-compose-glimmer`
- `edge-to-edge`
- `engage-sdk-integration`
- `migrate-xml-views-to-jetpack-compose`
- `navigation-3`
- `perfetto-sql`
- `perfetto-trace-analysis`
- `play-billing-library-version-upgrade`
- `r8-analyzer`
- `styles`
- `testing-setup`
- `verified-email`

从官方仓库刷新 skills 快照：

```powershell
.\scripts\sync-android-skills.ps1
```

也可以传入本地 `android/skills` 仓库路径：

```powershell
.\scripts\sync-android-skills.ps1 -Source C:\path\to\android-skills
```

## 验证

修改后运行本地验证脚本：

```powershell
.\scripts\validate-plugin.ps1
```

验证脚本会检查插件 manifest、打包 skill 的 frontmatter 名称、重复 skill 名称、本地 Markdown 引用，以及预期的 PowerShell 脚本。

## 许可证

插件外壳、脚本和文档使用 Apache-2.0 许可证。打包的 Android skill 内容来自 Google 的 Android skills，并通过 `NOTICE` 说明来源和归属。
