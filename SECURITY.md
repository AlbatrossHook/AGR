# Security Policy / 安全政策

## Reporting a Vulnerability / 报告安全漏洞

Please **do NOT** disclose security vulnerabilities in public GitHub Issues.
请**不要**在公开的 GitHub Issues 中直接披露安全漏洞细节。

Instead, send a report via email to **`1109162935@qq.com`** with:
请通过邮件发送至 **`1109162935@qq.com`**，并尽量包含以下信息：

- Affected AGR version (e.g. `v0.11.0-m20`) / 受影响版本
- Affected environment (Android version, device/SoC, guest OS, engine mode) / 环境信息
- Reproduction steps or proof of concept / 复现步骤或 PoC
- Potential impact assessment / 影响评估

We will review and respond as soon as possible.

## Verifying Official Downloads / 校验官方安装包

Always verify both:
1. File `SHA-256` against [`releases/SHA256SUMS.txt`](releases/SHA256SUMS.txt)
2. APK signing certificate `SHA-256` fingerprint using `apksigner verify --print-certs <file.apk>`:
   `8a51afba4d2325bb4705bdc3b2ec4e4bf719567b165211a2463a903996ba3f61`
