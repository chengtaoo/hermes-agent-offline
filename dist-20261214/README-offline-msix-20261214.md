# Hermes Agent v1.0.4 Windows x64 完整离线安装包

这是基于官方 `v1.0.4`、提交 `3158e0779add50282a6fa69e16e4eb2a26a9a623` 的 Windows x64 bundled MSIXBUNDLE 离线包。目标系统为 Windows 11 x64，最低构建号 22621（22H2）。

## 安装

将整个目录复制到内网 Windows 11 x64 机器，保持 `package.json`、`payload` 和脚本的相对位置不变。目录中的 18 个分卷合计约 1.64 GiB；安装时 Windows 临时目录还需要额外空间重组 MSIXBUNDLE。

双击 `Install-Hermes-Offline.cmd`，或执行：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\Install-Hermes-Offline.ps1
```

安装器会逐卷校验 SHA256、重组官方包、校验完整 SHA256，然后调用 `Add-AppxPackage`。安装完成后，从开始菜单启动 Hermes Agent。用户数据位于官方默认的 `%LOCALAPPDATA%\hermes`，安装器不会删除或迁移它。

## 验证

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\Verify-Offline-Msix.ps1
Get-AppxPackage -Name NousResearch.HermesBundled
```

安装包来自官方 Hermes R2 下载源；完整包 SHA256 和每个分卷 SHA256 记录在 `package.json` 与 `SHA256SUMS.txt` 中。当前工作机已完成分卷重组、官方包哈希校验和安装/启动验证。

## 注意

- 这是稳定版 `v1.0.4`，不是 canary；稳定版 MSIX 身份为 `NousResearch.HermesBundled`。
- 旧版 Inno 离线安装与 MSIX 身份不同，首次迁移请使用本完整包；后续同一 MSIX 家族可使用 `dist-20261118-update` 中的最小更新器机制。
- 当前机器若显示 `SignatureKind=Developer`，说明系统采用侧载/开发者签名信任策略；生产内网需按组织策略允许该官方包签名链。
