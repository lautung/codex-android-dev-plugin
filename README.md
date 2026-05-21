# Android Dev Codex Plugin

[中文说明](README_CN.md)

Android Dev is a Codex plugin for Android development on Windows. It bundles the official Android agent skills and PowerShell helper scripts for installing, verifying, and refreshing the Android CLI.

Official sources:

- Android Agent tools: https://developer.android.google.cn/tools/agents
- Android CLI: https://developer.android.google.cn/tools/agents/android-cli
- Android skills: https://developer.android.com/tools/agents/android-skills
- Source skills repository: https://github.com/android/skills

## Install in Codex

Use this GitHub repository as the plugin source:

```text
https://github.com/lautung/codex-android-dev-plugin
```

The repository root is the plugin root and contains `.codex-plugin/plugin.json`.

## Android CLI

The bundled `android-cli` skill expects the `android` command to be on PATH.

Verify the CLI:

```powershell
.\scripts\verify-android-cli.ps1
```

Install the CLI manually when it is missing:

```powershell
.\scripts\install-android-cli.ps1
```

The install script uses the official Windows download URL from Google and only runs when you invoke it.

## Bundled Skills

This plugin bundles a snapshot of the Android skills exposed by `android skills list`:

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

Refresh the snapshot from the official repository:

```powershell
.\scripts\sync-android-skills.ps1
```

You can also pass a local checkout path:

```powershell
.\scripts\sync-android-skills.ps1 -Source C:\path\to\android-skills
```

## Validation

Run the local validation script after changes:

```powershell
.\scripts\validate-plugin.ps1
```

The validation checks the plugin manifest, bundled skill frontmatter names, duplicate names, local Markdown references, and expected PowerShell scripts.

## License

The plugin wrapper, scripts, and documentation are licensed under Apache-2.0. Bundled Android skill content comes from Google's Android skills and is redistributed with notice in `NOTICE`.
