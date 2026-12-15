# 2026-12-14 目录式离线发行验证

本包不是把资源压进一个 EXE，而是官方 bundled MSIXBUNDLE 的 18 个小分片加本地安装脚本。脚本先验证每片 SHA256，重组后再验证完整 SHA256，最后调用 `Add-AppxPackage` 注册当前 Windows 用户的应用。

本机验证通过：

- 18/18 分片哈希通过，合计 1,763,255,363 字节。
- 重组 MSIXBUNDLE 的 SHA256 为 `f4bcd185d454701e9293a121eb4658fdb6b1d5b1a081780da42629955fa154c7`。
- Windows AppX 安装退出成功；包身份 `NousResearch.HermesBundled`、版本 `2026.8340.2061.0`、状态 `Ok`。
- 开始菜单注册成功；实际启动 Hermes 窗口成功，进程随后关闭。

这是使用官方 v1.0.4 stable bundled 资产的包装验证，不是干净虚拟机验收，也没有连接用户的真实内网模型。官方资产本身发布页已标注 Windows x64 native install/chat smoke 为 Passed；真实内网推理、企业代理、证书、API Key 和外部插件服务仍需在目标网络中配置和现场验证。
