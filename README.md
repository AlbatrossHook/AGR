<p align="center">
  <img src="assets/agr-logo.png" width="96" height="96" alt="AGR Logo" />
</p>

<h1 align="center">AGR — Any Guest Runtime</h1>

<p align="center">
  <strong>免 Root、支持 Android 10~17 GSI 与多发行版 Linux 桌面的移动端虚拟化运行时</strong>
</p>

<p align="center">
  <a href="README_EN.md">English</a> ·
  <a href="https://github.com/AlbatrossHook/AGR/releases">下载 Releases</a> ·
  <a href="releases/v0.11.0-m20.md">v0.11.0-m20 发布说明</a> ·
  <a href="CHANGELOG.md">更新日志</a> ·
  <a href="FAQ.md">常见问题</a>
</p>

---

> [!IMPORTANT]
> 本仓库用于 **AGR（Any Guest Runtime）** 的项目介绍与编译好的 Android Release APK 分发（安装包通过 [GitHub Releases](https://github.com/AlbatrossHook/AGR/releases) 附件提供，不提交至 Git 历史）。
> 安装包**不包含任何受版权约束的 `system.img`、商业 ROM 或第三方专有系统镜像**，请由用户自行导入合法镜像或从官方/公共镜像源获取。

## 核心特性

- **免 Root 双引擎运行时**
  - 默认 **UMK 用户态微内核**（有界进程池设计，降低 Android 12+ 虚幻进程杀后台风险），不要求宿主机 Root。
  - 提供可选 **HostBox 极速引擎**，并在支持硬件虚拟化的设备上支持运行态探测与回退。
- **跨版本 Android 10~17 GSI 兼容**
  - 零内置受版权 `system.img`，直接导入标准 AOSP / 第三方 GSI（`system.img` 或 OTA `payload.bin`）。
  - 按导入镜像动态生成兼容描述与运行环境配置，兼容 Android 10+ `W^X` 与 16KB 页对齐设备。
- **Vulkan-First + Google ANGLE 图形加速**
  - 基于 `kumquat` + `gfxstream` Vulkan 与 Google `ANGLE`（GLES 1/2/3），覆盖 Adreno、Mali 等常见移动 GPU。
  - Linux 客机自动探测 `Turnip+Zink` → `VirGL` → 软件渲染回退链路并输出 GPU 状态。
- **多发行版 Linux 桌面与免 Root OCI/Docker**
  - 支持 **Ubuntu、Debian、Alpine、Arch Linux** 等发行版，支持 Wayland 桌面、宿主输入法透传与自适应视口分辨率。
  - 内置免 Root OCI/Docker 桥接与兼容 CLI，支持跨实例共享镜像层、容器隔离与孤儿层安全回收。
- **共享 Web 控制台、无线投屏与快照**
  - 内置多 VM 共享 Web 控制台（支持独立终端、文件/应用管理与动态缩放）。
  - 支持 PIN 无线投屏 / DLNA、冷快照回滚与 UMK 实时运行态内存/Binder 热快照秒级恢复。
- **外设桥接、嵌套 ADB 与一键诊断**
  - 按需支持双向音频、相机、传感器、剪贴板、共享目录、嵌套 ADB 与脱敏诊断包导出。

## 已实测兼容设备（参考）

以下为当前已实测通过的代表性 Android 真机（免 Root 宿主运行标准 AOSP 14 GSI）：

| 设备型号 | 平台 / GPU | 宿主 Android 版本 | 引擎与图形验证结果 |
| :--- | :--- | :--- | :--- |
| **Xiaomi 2312DRAABC** | MediaTek / `Mali-G57 MC2` | Android 15 (`arm64-v8a`) | 通过（Vulkan / GLES 3.2、音频、相机、WebView） |
| **realme RMX3357** | MediaTek / `Mali-G77 MC9` | Android 13 (`arm64-v8a`) | 通过（Vulkan / GLES 3.2、音频、相机、WebView） |
| **OPPO PJT110** | Qualcomm / `Adreno (TM) 619` | Android 15 (`arm64-v8a`) | 通过（Vulkan / GLES 3.1、WebView / V8、Linux VirGL/Turnip） |
| **OPPO PGW110** | Qualcomm / `Adreno (TM) 730` | Android 16 (`arm64-v8a`) | 通过（Vulkan / GLES 3.1、嵌套 ADB、热重启持久化） |

## 下载与安装

### 当前最新版本

| 项目 | 值 |
| :--- | :--- |
| 版本号 | `v0.11.0-m20`（`versionCode: 110020`） |
| 包名 | `qing.agr.runtime` |
| 支持架构 | `arm64-v8a`（16KB 页对齐） |
| 最低系统要求 | Android 10（API 29）及以上，目标 API 35 |
| 下载文件 | [`AGR-v0.11.0-m20-arm64-v8a.apk`](https://github.com/AlbatrossHook/AGR/releases/tag/v0.11.0-m20) |
| 校验清单 | [`releases/SHA256SUMS.txt`](releases/SHA256SUMS.txt) · [`releases/latest.json`](releases/latest.json) |

> 发布前或下载后请务必核对 `SHA-256` 校验值，确保安装包来自官方 Release 且未被篡改。

### 方式一：手机直接安装

1. 打开 [Releases 页面](https://github.com/AlbatrossHook/AGR/releases/tag/v0.11.0-m20)，下载 `AGR-v0.11.0-m20-arm64-v8a.apk` 与 `AGR-v0.11.0-m20-arm64-v8a.apk.sha256`。
2. 核对校验值后点击 APK 安装（首次需允许浏览器/文件管理器安装未知来源应用）。
3. 启动 **AGR**，阅读并同意《用户协议》与《隐私政策》后即可导入 GSI 或创建 Linux 环境。

### 方式二：通过 `adb` 静默覆盖安装

```bash
adb push AGR-v0.11.0-m20-arm64-v8a.apk /data/local/tmp/agr.apk
adb shell "pm install -r -g /data/local/tmp/agr.apk && rm -f /data/local/tmp/agr.apk"
```

### 校验 SHA-256

**Linux / macOS：**
```bash
sha256sum -c AGR-v0.11.0-m20-arm64-v8a.apk.sha256
# 或手动比对：
sha256sum AGR-v0.11.0-m20-arm64-v8a.apk
```

**Windows PowerShell：**
```powershell
Get-FileHash .\AGR-v0.11.0-m20-arm64-v8a.apk -Algorithm SHA256
```

与 [`releases/SHA256SUMS.txt`](releases/SHA256SUMS.txt) 中的哈希值完全一致即表明文件完整。

## 快速上手

1. **Android 客机**：点击 **Import GSI** 选择本地标准 `system.img` 或 OTA `payload.bin`，配置实例后点击 **Start VM**；可在手机或电脑通过 `adb forward tcp:15555 tcp:15555 && adb connect 127.0.0.1:15555` 连接客机 ADB。
2. **Linux 客机**：选择 Ubuntu / Debian / Alpine / Arch 模板自动下载根文件系统，按需部署桌面环境并开启 Web 控制台或终端。
3. **局域网安全提示**：开启局域网 Web 控制台、无线投屏或嵌套 ADB 时，请仅在可信网络环境中使用并开启访问认证。

更多排障与细节请参阅 [FAQ.md](FAQ.md)。

## 合规、隐私与许可

- **二进制分发协议**：AGR 客户端按 [用户协议（中文）](legal/USER_AGREEMENT_ZH.txt) / [User Agreement (EN)](legal/USER_AGREEMENT_EN.txt) 分发与使用。
- **隐私政策**：坚持本地优先、零广告追踪，详见 [隐私政策（中文）](legal/PRIVACY_POLICY_ZH.txt) / [Privacy Policy (EN)](legal/PRIVACY_POLICY_EN.txt)。
- **第三方开源组件**：AGR 基于并集成多项第三方开源组件，许可证全文见 [THIRD_PARTY_NOTICES.txt](legal/THIRD_PARTY_NOTICES.txt)。
- **联系与反馈**：请通过 [GitHub Issues](https://github.com/AlbatrossHook/AGR/issues) 提交问题/建议，或发送邮件至 `1109162935@qq.com`。
