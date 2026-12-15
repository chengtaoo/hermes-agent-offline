# Hermes Agent v1.0.4 同系列最小更新器

这个目录只包含更新器和目标版本元数据，不携带 Hermes bundled 运行时。它适用于已经安装了稳定版 MSIX 身份 `NousResearch.HermesBundled` 的机器。

当前完整包版本为 `2026.8340.2061.0`（Hermes Agent `v1.0.4`）。因此本目录是“未来稳定版同系列更新器模板”，不是另一个可立即升级到更高版本的运行时包；发布下一版 MSIXBUNDLE 时，需同步替换 `update.json` 中的 `targetVersion`、`packageFile` 和 `sha256`。

## 使用

把目标版本的官方 MSIXBUNDLE 放在内网文件共享或本机路径，然后运行：

```powershell
.\Update-Hermes-MSIX.ps1 -PackagePath '\\server\share\HermesBundled-target.msixbundle'
```

也可以把 `PackagePath` 作为参数传给 `Update-Hermes-MSIX.cmd`。更新器先检查当前包身份、版本和目标 SHA256，再调用 `Add-AppxPackage`；Windows 会依据 MSIX block map 复用未变化的包块。用户配置、凭据、会话和 `%LOCALAPPDATA%\hermes` 不由更新器修改。

## 重要限制

之前的 Hermes Offline Inno 安装不是这个 MSIX 身份。检测到旧版 Inno 时，更新器会停止，不会覆盖旧安装，也不会删除用户数据。旧 Inno 到新版 MSIX 的第一次迁移必须使用完整 bundled 包；完成迁移后，后续同一 MSIX 家族的版本才适合用这个最小更新器。

稳定版和 canary 的身份可能不同，不能强行当作原地更新；本目录只接受 `NousResearch.HermesBundled` 稳定包。
