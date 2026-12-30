# Frequently Asked Questions (FAQ)

[简体中文](FAQ.md) · [Back to Home](README_EN.md)

---

### 1. What are the device requirements?

- **Android Version**: Android 10 (API 29) or higher, targeting API 35.
- **CPU Architecture**: Current public Release APKs ship **`arm64-v8a`** (16 KB ELF page-aligned for modern 16 KB devices).
- **Storage**: The APK is ~30 MB, while Android GSIs and Linux desktops typically require **8 GB+ free storage** (16 GB+ recommended).
- **Root**: **NOT required**.

### 2. How do I verify the downloaded APK?

Download both the `.apk` and `.apk.sha256` from the [Releases page](https://github.com/AlbatrossHook/AGR/releases) (or check [`releases/SHA256SUMS.txt`](releases/SHA256SUMS.txt)):

```bash
sha256sum -c AGR-v0.11.0-m21-arm64-v8a.apk.sha256
```

Windows PowerShell:
```powershell
Get-FileHash .\AGR-v0.11.0-m21-arm64-v8a.apk -Algorithm SHA256
```

Do not install if the checksum does not match.

### 3. Why is `system.img` not included? How do I import a guest OS?

To respect copyright and licensing boundaries, AGR **does NOT bundle copyrighted `system.img` files or commercial ROMs**.

- **Android Guest**: Obtain a standard AOSP or third-party GSI (`system.img` or OTA `payload.bin`) legally, then tap **Import GSI** inside AGR.
- **Linux Guest**: Choose Ubuntu, Debian, Alpine, or Arch Linux inside AGR to fetch a rootfs directly from your chosen official/public mirror.

### 4. Will upgrading delete my VMs?

The Release package ID is **`qing.agr.runtime`**. Upgrading over an earlier Release build with the same signing key (or via `pm install -r`) preserves your local instances and data.
Different package IDs (such as test builds) install **side by side** with separate data directories. Always back up important data or snapshots before major upgrades.

### 5. Why is the guest killed after running in the background?

Android 12+ Phantom Process Killer and aggressive OEM battery savers may terminate background processes:

- Exempt AGR from battery optimization and enable background activity / auto-start if your ROM offers it.
- On Android 12+, consider disabling child-process restrictions in Developer Options if kills persist.
- UMK already uses a bounded process pool to minimize triggering system limits.

### 6. What should I do if I see a black screen or rendering glitch?

- Ensure your host device has working Vulkan drivers and up-to-date system firmware.
- For Linux guests, inspect GPU backend status (`Turnip+Zink` / `VirGL` / `llvmpipe`) and try software fallback if a vendor driver misbehaves.
- Try resetting display resolution, restarting the VM, and exporting a diagnostics bundle for bug reporting.

### 7. Is LAN Web Console / nested ADB safe?

- Enabling LAN access for Web Console, Wireless Cast, or ADB forwarding opens local network ports.
- **Only enable them on trusted networks** and turn on authentication tokens. Avoid exposing ports on public Wi-Fi.

### 8. Does AGR upload my data? What about Release license gating?

- AGR is **local-first with zero ad/analytics/crash/push SDKs** and no cloud account system. It does not upload images, files, clipboard contents, or logs to developer servers.
- Some restricted developer capabilities in Release builds may be gated offline; device identifiers are read locally only after you accept the Privacy Policy and actively trigger request-code generation. See [Privacy Policy](legal/PRIVACY_POLICY_EN.txt) and [User Agreement](legal/USER_AGREEMENT_EN.txt).

### 9. How do I report a bug?

1. Copy the AGR version from the About page (e.g. `v0.11.0-m21`).
2. Optionally export a diagnostics bundle (serial number / IMEI are excluded by default; review before sharing).
3. Submit an issue via [GitHub Issues](https://github.com/AlbatrossHook/AGR/issues), join [Tencent QQ Channel【AGR沙箱】](https://pd.qq.com/s/gem484qp3m?b=9), or email `1109162935@qq.com`.
