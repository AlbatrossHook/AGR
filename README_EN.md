<p align="center">
  <img src="assets/agr-logo.png" width="96" height="96" alt="AGR Logo" />
</p>

<h1 align="center">AGR — Any Guest Runtime</h1>

<p align="center">
  <strong>Rootless mobile virtualization runtime for Android 10–17 GSI &amp; multi-distro Linux desktops</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/github/v/release/AlbatrossHook/AGR?include_prereleases&label=Release&color=2563EB" alt="Release" />
  <img src="https://img.shields.io/github/downloads/AlbatrossHook/AGR/total?label=Downloads&color=0EA5E9" alt="Downloads" />
  <img src="https://img.shields.io/badge/Android-10%2B%20(API%2029–35)-3DDC84?logo=android&logoColor=white" alt="Android 10+" />
  <img src="https://img.shields.io/badge/ABI-arm64--v8a%20%7C%2016KB-1E3A8A" alt="arm64-v8a 16KB" />
  <img src="https://img.shields.io/badge/Root-Not%20Required-10B981" alt="No Root" />
</p>

<p align="center">
  <a href="README.md">简体中文</a> ·
  <a href="https://github.com/AlbatrossHook/AGR/releases">Download Releases</a> ·
  <a href="releases/v0.11.0-m21.md">v0.11.0-m21 Notes</a> ·
  <a href="CHANGELOG.md">Changelog</a> ·
  <a href="FAQ_EN.md">FAQ</a> ·
  <a href="https://pd.qq.com/s/gem484qp3m?b=9">Community (QQ Channel)</a>
</p>

<p align="center">
  <img src="assets/demo.gif" width="760" alt="AGR Demo Showcase" />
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

## Screenshots (Real Non-Rooted Devices)

### Android Host & Guests (OPPO PGW110 / Android 16)

| Android 14 App Drawer | Android 14 Settings | LineageOS 24.0 (Android 17) | Release About Page |
| :---: | :---: | :---: | :---: |
| <img src="assets/screenshots/android-guest.png" width="195" alt="Android 14 App Drawer" /> | <img src="assets/screenshots/android-settings.png" width="195" alt="Android 14 Settings" /> | <img src="assets/screenshots/lineageos-guest.png" width="195" alt="LineageOS 24.0 (Android 17) About" /> | <img src="assets/screenshots/about-release.png" width="195" alt="AGR Release About Page" /> |

### Linux Desktop AI Apps (OPPO PJT110 / Android 15 · Ubuntu 24.04 ARM64)

| TRAE CN (`1.107.1` · arm64 `.deb`) | ZCode (`4.2.1` · arm64 AppImage) |
| :---: | :---: |
| <img src="assets/screenshots/linux-trae.png" width="420" alt="TRAE CN on Ubuntu 24.04 ARM64" /> | <img src="assets/screenshots/linux-zcode.png" width="420" alt="ZCode 4.2.1 on Ubuntu 24.04 ARM64" /> |

### Linux CLI AI Coding Agents (Xiaomi 2312DRAABC / Android 15 · Ubuntu 24.04 ARM64)

| OpenAI Codex CLI (`0.180.0`) | Pi Coding Agent (`1.12.0`) | Claude Code (`2.1.358`) |
| :---: | :---: | :---: |
| <img src="assets/screenshots/linux-codex.png" width="280" alt="OpenAI Codex CLI on Ubuntu 24.04 ARM64" /> | <img src="assets/screenshots/linux-pi.png" width="280" alt="Pi Coding Agent on Ubuntu 24.04 ARM64" /> | <img src="assets/screenshots/linux-claude.png" width="280" alt="Claude Code on Ubuntu 24.04 ARM64" /> |

> **Compatibility notes**:
> - **GUI Electron apps**: Both `TRAE CN` and `ZCode 4.2.1` run cleanly on `1280×720 @ 96 DPI` (`HostBox` Ubuntu 24.04 ARM64) with all shared libraries satisfied (`xdg-utils`, `libnss3`, `libgbm1`, `libasound2`; AppImage extracted via `--appimage-extract` without FUSE). Under **default `virgl` hardware acceleration** (`VIRGL_USE_INTEGER=1` + `MESA_GL_VERSION_OVERRIDE=3.2COMPAT`), crisp text renders with only `--no-sandbox --disable-dev-shm-usage --force-device-scale-factor=1` (`v0.11.0-m21` fixes the prior `--disable-gpu` workaround, lowers default Linux DPI to `96`, and displays a single-line panel clock).
> - **CLI AI agents**: Installed via native ARM64 Node.js `v22.20.0` (`@openai/codex`, `@earendil-works/pi-coding-agent`, `@anthropic-ai/claude-code`) with zero install or runtime stderr errors; all three launch full TUIs (`Claude Code`'s HTTP `403` reflects regional API access restriction, not a runtime issue).
>
> Captured live on non-rooted devices (IMEI/MAC remain hidden, showing only virtual NAT IP `10.0.2.15`; Linux GUI & CLI screenshots captured directly from the guest framebuffer with zero host overlays). See the HD demo video on the [Releases page](https://github.com/AlbatrossHook/AGR/releases/tag/v0.11.0-m21).
>
> *Disclaimer: Screenshots demonstrate compatibility with user-supplied images and apps only. AGR is not affiliated with or endorsed by AOSP, LineageOS, Ubuntu, Debian, Alpine, Arch Linux, TRAE, ZCode, OpenAI, Pi, Anthropic, or any device manufacturer, and does not distribute OS images or third-party app binaries.*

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
| Version | `v0.11.0-m21` (`versionCode: 110021`) |
| Package Name | `qing.agr.runtime` |
| ABI | `arm64-v8a` (16 KB page-aligned) |
| Requirements | Android 10 (API 29) or higher, target API 35 |
| Download | [`AGR-v0.11.0-m21-arm64-v8a.apk`](https://github.com/AlbatrossHook/AGR/releases/tag/v0.11.0-m21) |
| File SHA-256 | `5190ee061a21f3764281c3753fd9fac7d1ab2ef6dd0f43eeb5fba535681b2534` |
| Signing Cert SHA-256 | `8a51afba4d2325bb4705bdc3b2ec4e4bf719567b165211a2463a903996ba3f61` |
| Metadata | [`releases/SHA256SUMS.txt`](releases/SHA256SUMS.txt) · [`releases/latest.json`](releases/latest.json) |

> Always verify the `SHA-256` checksum after downloading to ensure integrity and authenticity.

### Option 1: Install Directly on Phone

1. Open the [v0.11.0-m21 Release page](https://github.com/AlbatrossHook/AGR/releases/tag/v0.11.0-m21) and download `AGR-v0.11.0-m21-arm64-v8a.apk` plus `AGR-v0.11.0-m21-arm64-v8a.apk.sha256`.
2. Verify the checksum, then tap the APK to install (allow installs from your browser/file manager if prompted).
3. Launch **AGR**, review and accept the User Agreement & Privacy Policy, then import a GSI or provision a Linux VM.

### Option 2: Install via `adb`

```bash
adb push AGR-v0.11.0-m21-arm64-v8a.apk /data/local/tmp/agr.apk
adb shell "chmod 0644 /data/local/tmp/agr.apk && pm install -r -g /data/local/tmp/agr.apk && rm -f /data/local/tmp/agr.apk"
```

### Verify SHA-256

**Linux / macOS:**
```bash
sha256sum -c AGR-v0.11.0-m21-arm64-v8a.apk.sha256
# or manually:
sha256sum AGR-v0.11.0-m21-arm64-v8a.apk
```

**Windows PowerShell:**
```powershell
Get-FileHash .\AGR-v0.11.0-m21-arm64-v8a.apk -Algorithm SHA256
```

Confirm the output matches [`releases/SHA256SUMS.txt`](releases/SHA256SUMS.txt). To verify the official signing certificate:

```bash
apksigner verify --print-certs AGR-v0.11.0-m21-arm64-v8a.apk
```

Expected `SHA-256 digest`: `8a51afba4d2325bb4705bdc3b2ec4e4bf719567b165211a2463a903996ba3f61`.

## Known Limitations & Roadmap

### Current Limitations
- Public Release APKs currently target `arm64-v8a` only (16 KB page-aligned); `x86_64` APKs are not published yet.
- No copyrighted `system.img` or commercial ROMs are bundled; bring your own legal images or download Linux rootfs from public mirrors.
- Android 12+ and some OEM ROMs may require battery exemptions or disabling child-process limits for reliable background execution.

### Roadmap
- Expand compatibility across Android 10–17 GSIs and Linux distributions (Ubuntu / Debian / Alpine / Arch).
- Evaluate publishing `x86_64` builds, OEM keep-alive guides, and in-app update checks powered by `releases/latest.json`.

## Community

- **Tencent QQ Channel (腾讯频道【AGR沙箱】)**: [Join here](https://pd.qq.com/s/gem484qp3m?b=9)
- **GitHub Issues**: [Bug reports & feature requests](https://github.com/AlbatrossHook/AGR/issues)

## Quick Start

1. **Android Guest**: Tap **Import GSI**, choose a standard `system.img` or OTA `payload.bin`, then tap **Start VM**. Connect guest ADB via `adb forward tcp:15555 tcp:15555 && adb connect 127.0.0.1:15555`.
2. **Linux Guest**: Pick an Ubuntu / Debian / Alpine / Arch profile to download its rootfs, optionally install a desktop environment, and open the terminal or Web Console.
3. **LAN Security Note**: Only enable LAN Web Console, Wireless Cast, or ADB forwarding on trusted networks with authentication enabled.

See [FAQ_EN.md](FAQ_EN.md) for troubleshooting and common questions.

## Legal, Privacy & Third-Party Notices

- **Distribution Terms**: AGR binaries are provided under the [User Agreement (EN)](legal/USER_AGREEMENT_EN.txt) / [用户协议（中文）](legal/USER_AGREEMENT_ZH.txt).
- **Privacy**: Local-first design with zero ad/analytics SDKs; see [Privacy Policy (EN)](legal/PRIVACY_POLICY_EN.txt) / [隐私政策（中文）](legal/PRIVACY_POLICY_ZH.txt).
- **Open-Source Notices**: Bundled third-party open-source components are governed by their respective licenses listed in [THIRD_PARTY_NOTICES.txt](legal/THIRD_PARTY_NOTICES.txt).
- **Security Policy**: See [SECURITY.md](SECURITY.md) (do not disclose vulnerabilities in public issues).
- **Contact & Feedback**: Open an issue on [GitHub Issues](https://github.com/AlbatrossHook/AGR/issues), join the [QQ Channel](https://pd.qq.com/s/gem484qp3m?b=9), or email `1109162935@qq.com`.
