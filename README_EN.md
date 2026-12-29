<p align="center">
  <img src="assets/agr-logo.png" width="96" height="96" alt="AGR Logo" />
</p>

<h1 align="center">AGR — Any Guest Runtime</h1>

<p align="center">
  <strong>Rootless mobile virtualization runtime for Android 10–17 GSI &amp; multi-distro Linux desktops</strong>
</p>

<p align="center">
  <a href="README.md">简体中文</a> ·
  <a href="https://github.com/AlbatrossHook/AGR/releases">Download Releases</a> ·
  <a href="releases/v0.11.0-m20.md">v0.11.0-m20 Notes</a> ·
  <a href="CHANGELOG.md">Changelog</a> ·
  <a href="FAQ_EN.md">FAQ</a>
</p>

---

> [!IMPORTANT]
> This repository hosts project documentation and compiled Android Release APK distribution for **AGR (Any Guest Runtime)**. APKs are attached to [GitHub Releases](https://github.com/AlbatrossHook/AGR/releases) rather than committed into Git history.
> Packages **do NOT bundle copyrighted `system.img` files, commercial ROMs, or proprietary OS images**. Bring your own legally obtained images or download from official public mirrors.

## Key Features

- **Rootless Dual-Engine Runtime**
  - Default **UMK user-space microkernel** with a bounded stub process pool (helps prevent Android 12+ Phantom Process Killer termination) and zero host-root requirement.
  - Optional **HostBox** fast engine with runtime capability detection and graceful fallback.
- **Android 10–17 GSI Compatibility**
  - Imports standard AOSP / third-party GSIs (`system.img` or OTA `payload.bin`) with dynamic compatibility synthesis.
  - Compatible with Android 10+ `W^X` restrictions and 16 KB page-size devices.
- **Vulkan-First + Google ANGLE Graphics**
  - Uses `kumquat` + `gfxstream` Vulkan and Google `ANGLE` (GLES 1/2/3) across Adreno, Mali, and desktop Vulkan GPUs.
  - Linux guests automatically probe `Turnip+Zink` → `VirGL` → software rendering and report GPU status.
- **Multi-Distro Linux Desktops & Rootless OCI/Docker**
  - Runs **Ubuntu, Debian, Alpine, and Arch Linux** with Wayland desktop support, host IME forwarding, and dynamic viewport resizing.
  - Built-in rootless OCI/Docker bridge and CLI with shared image layers, per-VM container isolation, and safe orphan-layer pruning.
- **Shared Web Console, Wireless Cast & Snapshots**
  - Multi-VM Web Console with terminal, file/app management, and resizable workspaces.
  - Supports PIN wireless cast / DLNA, cold snapshot rollback, and fast UMK live memory/Binder snapshot restore.
- **Peripherals, Nested ADB & Diagnostics**
  - On-demand bidirectional audio, camera, sensors, clipboard, shared folders, nested ADB, and one-tap sanitized diagnostics bundle export.

## Verified Device Matrix (Reference)

Representative non-rooted Android devices tested with standard AOSP 14 GSI:

| Device Model | SoC / GPU | Host Android | Result |
| :--- | :--- | :--- | :--- |
| **Xiaomi 2312DRAABC** | MediaTek / `Mali-G57 MC2` | Android 15 (`arm64-v8a`) | PASS (Vulkan / GLES 3.2, Audio, Camera, WebView) |
| **realme RMX3357** | MediaTek / `Mali-G77 MC9` | Android 13 (`arm64-v8a`) | PASS (Vulkan / GLES 3.2, Audio, Camera, WebView) |
| **OPPO PJT110** | Qualcomm / `Adreno (TM) 619` | Android 15 (`arm64-v8a`) | PASS (Vulkan / GLES 3.1, WebView / V8, Linux VirGL/Turnip) |
| **OPPO PGW110** | Qualcomm / `Adreno (TM) 730` | Android 16 (`arm64-v8a`) | PASS (Vulkan / GLES 3.1, Nested ADB, persistent reboot) |

## Download & Installation

### Latest Release

| Field | Value |
| :--- | :--- |
| Version | `v0.11.0-m20` (`versionCode: 110020`) |
| Package Name | `qing.agr.runtime` |
| ABI | `arm64-v8a` (16 KB page-aligned) |
| Requirements | Android 10 (API 29) or higher, target API 35 |
| Download | [`AGR-v0.11.0-m20-arm64-v8a.apk`](https://github.com/AlbatrossHook/AGR/releases/tag/v0.11.0-m20) |
| Metadata | [`releases/SHA256SUMS.txt`](releases/SHA256SUMS.txt) · [`releases/latest.json`](releases/latest.json) |

> Always verify the `SHA-256` checksum after downloading to ensure integrity and authenticity.

### Option 1: Install Directly on Phone

1. Open the [v0.11.0-m20 Release page](https://github.com/AlbatrossHook/AGR/releases/tag/v0.11.0-m20) and download `AGR-v0.11.0-m20-arm64-v8a.apk` plus `AGR-v0.11.0-m20-arm64-v8a.apk.sha256`.
2. Verify the checksum, then tap the APK to install (allow installs from your browser/file manager if prompted).
3. Launch **AGR**, review and accept the User Agreement & Privacy Policy, then import a GSI or provision a Linux VM.

### Option 2: Install via `adb`

```bash
adb push AGR-v0.11.0-m20-arm64-v8a.apk /data/local/tmp/agr.apk
adb shell "pm install -r -g /data/local/tmp/agr.apk && rm -f /data/local/tmp/agr.apk"
```

### Verify SHA-256

**Linux / macOS:**
```bash
sha256sum -c AGR-v0.11.0-m20-arm64-v8a.apk.sha256
# or manually:
sha256sum AGR-v0.11.0-m20-arm64-v8a.apk
```

**Windows PowerShell:**
```powershell
Get-FileHash .\AGR-v0.11.0-m20-arm64-v8a.apk -Algorithm SHA256
```

Confirm the output matches [`releases/SHA256SUMS.txt`](releases/SHA256SUMS.txt).

## Quick Start

1. **Android Guest**: Tap **Import GSI**, choose a standard `system.img` or OTA `payload.bin`, then tap **Start VM**. Connect guest ADB via `adb forward tcp:15555 tcp:15555 && adb connect 127.0.0.1:15555`.
2. **Linux Guest**: Pick an Ubuntu / Debian / Alpine / Arch profile to download its rootfs, optionally install a desktop environment, and open the terminal or Web Console.
3. **LAN Security Note**: Only enable LAN Web Console, Wireless Cast, or ADB forwarding on trusted networks with authentication enabled.

See [FAQ_EN.md](FAQ_EN.md) for troubleshooting and common questions.

## Legal, Privacy & Third-Party Notices

- **Distribution Terms**: AGR binaries are provided under the [User Agreement (EN)](legal/USER_AGREEMENT_EN.txt) / [用户协议（中文）](legal/USER_AGREEMENT_ZH.txt).
- **Privacy**: Local-first design with zero ad/analytics SDKs; see [Privacy Policy (EN)](legal/PRIVACY_POLICY_EN.txt) / [隐私政策（中文）](legal/PRIVACY_POLICY_ZH.txt).
- **Open-Source Notices**: Bundled third-party open-source components are governed by their respective licenses listed in [THIRD_PARTY_NOTICES.txt](legal/THIRD_PARTY_NOTICES.txt).
- **Contact & Feedback**: Open an issue on [GitHub Issues](https://github.com/AlbatrossHook/AGR/issues) or email `1109162935@qq.com`.
