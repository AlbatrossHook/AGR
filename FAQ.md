# 常见问题（FAQ）

[English](FAQ_EN.md) · [返回首页](README.md)

---

### 1. 安装对手机有什么要求？

- **系统版本**：Android 10（API 29）及以上，目标 API 35。
- **CPU 架构**：当前公开 Release APK 仅包含 **`arm64-v8a`**（16KB ELF 页对齐，兼容新式 16KB 页 Android 设备）。
- **存储空间**：安装包本身约 30 MB，但运行 Android GSI 或 Linux 桌面镜像通常需要预留 **8 GB 以上**可用存储空间（建议 16 GB+）。
- **Root 权限**：**不需要 Root**。

### 2. 如何校验下载的 APK 是否完整安全？

请同时下载 Release 页面的 `.apk` 和 `.apk.sha256`（或参考 [`releases/SHA256SUMS.txt`](releases/SHA256SUMS.txt)）：

```bash
sha256sum -c AGR-v0.11.0-m20-arm64-v8a.apk.sha256
```

Windows PowerShell：
```powershell
Get-FileHash .\AGR-v0.11.0-m20-arm64-v8a.apk -Algorithm SHA256
```

若哈希值不一致，请勿安装并重新从官方 [Releases 页面](https://github.com/AlbatrossHook/AGR/releases) 下载。

### 3. 为什么安装包不包含 `system.img`？怎么导入系统？

为遵守版权合规原则，AGR 遵循「运行时与系统镜像分离」原则，**不内置任何受版权约束的 `system.img` 或商业 ROM**。

- **Android 客机**：请自行准备合法获取的标准 AOSP / 第三方 GSI（`system.img` 或 OTA `payload.bin`），在 App 内点击 **Import GSI** 导入。
- **Linux 客机**：直接在 App 内选择 Ubuntu、Debian、Alpine 或 Arch Linux 模板，程序会从你选定的官方/公共镜像源（如清华、中科大、阿里云、官方源）下载根文件系统。

### 4. 升级新版本会丢失虚拟机数据吗？

正式版包名为 **`qing.agr.runtime`**。从同一正式版旧版本使用相同签名覆盖升级（或 `pm install -r`）会保留本地实例与数据。
若之前安装过不同包名的测试构建，二者会**并存**为两个独立应用，数据目录互不干扰。重大变更或实验操作前仍建议先备份重要数据或导出快照。

### 5. 为什么客机在后台一段时间后会被系统关闭？

Android 12+ 的 Phantom Process Killer（虚幻进程限制）以及部分厂商省电策略会限制后台进程：

- 将 AGR 设为「允许后台高耗电 / 不优化电池 / 自启动（如适用）」。
- 若系统提示或仍频繁被杀，在 Android 12+ 设备的开发者选项中关闭「停用子进程限制 / Monitor phantom processes」（视系统版本而定）。
- UMK 默认已采用有界进程池设计以尽量降低触发概率。

### 6. 客机黑屏或图形异常怎么办？

- 确认宿主设备支持 Vulkan 并检查是否为最新系统驱动。
- 对 Linux 客机，可在状态中确认 GPU 后端（`Turnip+Zink` / `VirGL` / `llvmpipe`）；若某特定硬件驱动出现渲染异常，可尝试切换为软件渲染回退排查。
- 尝试重置实例显示分辨率或重启实例，并通过 App 导出诊断包反馈。

### 7. 局域网 Web 控制台与嵌套 ADB 安全吗？

- 开启局域网 Web 控制台、无线投屏或 ADB 转发时，接口会在本地网络监听。
- **请仅在可信 Wi-Fi / 局域网环境开启**，并务必启用访问认证令牌（Token），不要在公共 Wi-Fi 上暴露端口。

### 8. AGR 会上传我的数据吗？Release 授权说明是什么？

- AGR 坚持**本地优先、零广告追踪**：不包含广告 SDK、分析 SDK、崩溃上报 SDK 或推送 SDK，没有云端账号体系，也不会将镜像、文件、剪贴板或日志上传至开发者服务器。
- Release 构建中部分受限开发功能可能受本地离线授权策略控制；相关设备标识仅在你同意隐私政策并主动操作生成申请码时于本地读取与计算。详情见 [隐私政策](legal/PRIVACY_POLICY_ZH.txt) 与 [用户协议](legal/USER_AGREEMENT_ZH.txt)。

### 9. 如何反馈问题？

1. 打开 App「关于」页记录版本号（如 `v0.11.0-m20`）。
2. 如需日志，使用 App 内一键导出诊断包功能（默认不包含序列号/IMEI，分享前请自行检查敏感信息）。
3. 前往 [GitHub Issues](https://github.com/AlbatrossHook/AGR/issues) 选择 Bug 模板提交，也可在 [腾讯频道【AGR沙箱】](https://pd.qq.com/s/gem484qp3m?b=9) 交流或联系 `1109162935@qq.com`。
