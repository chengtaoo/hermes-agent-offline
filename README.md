# Hermes Agent Windows Offline Distribution

本仓库用于维护 Hermes Agent Windows x64 完整离线安装器和同系列最小更新器。

当前发布：Hermes Agent `v1.0.4`，官方提交 `3158e0779add50282a6fa69e16e4eb2a26a9a623`。

## 下载完整离线包

请从 GitHub Releases 下载 `v1.0.4-offline`：

- `Hermes-Offline-v1.0.4-installer-kit.zip`：安装脚本、元数据、校验清单和说明；
- `part-00.msix.part` 至 `part-17.msix.part`：官方 MSIXBUNDLE 分卷（共 18 个）。

先解压 installer kit，建立 `payload` 子目录，把 18 个分卷放入其中形成 `payload/part-XX.msix.part` 结构，然后运行 `Install-Hermes-Offline.cmd`。安装器会先校验每卷和完整包 SHA256，再调用 Windows AppX 安装服务。

## 最小更新器

`dist-20261214-update` 只适用于已经安装 `NousResearch.HermesBundled` 的同系列 MSIX。旧版 Inno/目录式安装首次迁移仍须使用完整离线包。未来稳定版发布时，更新 `update.json` 的目标版本、文件名和 SHA256。

## 范围

包内包含官方 bundled Windows 运行时和基础插件；模型权重、内网模型 API、OAuth、第三方消息服务和企业证书仍由部署环境提供。目标系统是 Windows 11 x64，最低构建号 22621。
