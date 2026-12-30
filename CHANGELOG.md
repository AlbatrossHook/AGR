# Changelog / 更新日志

所有公开 Release 版本的用户可见变更记录于此（格式参考 [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)）。

---

## [v0.11.0-m21] - 2026-12-30

### 中文

#### 修复与兼容性
- **Linux VirGL Electron 文本渲染修复**：启用 `VIRGL_USE_INTEGER=1` 与 `MESA_GL_VERSION_OVERRIDE=3.2COMPAT`（同步更新 `legal/THIRD_PARTY_NOTICES.txt`），`TRAE CN` 与 `ZCode 4.2.1` 在默认 `virgl` 硬件加速下即可清晰显示文字，无需 `--disable-gpu`。
- **Linux 默认 DPI 与桌面修复**：默认 DPI 调整为 `96` 并同步渲染缩放配置，修复 `XFCE4` 顶栏时钟换行裁切（改为单行 `%m-%d %H:%M`）与 `Xwayland` 就绪探测。
- **「关于」页安全区适配**：补充 `systemBars` + `displayCutout` 顶部安全区边距，避免标题栏与宿主状态栏重叠。
- **Linux 系统调用与发行版修复**：HostBox 补充 `/proc/sys/fs/inotify/*` 只读回退并停止 Linux `AF_NETLINK` `bind()` 错误降级；修复 `tar` 时间保留与 Arch Linux `pacman` 初始化流程。
- **Android 12（API 31）与音频/图形稳定性**：对齐 API 31–32 Wi-Fi / Connectivity / Audio 接口并支持非 S16 PCM；修复渲染冷连接竞态与全黑合成覆盖、解耦呈现锁、优化投屏/DLNA 预热与音画同步，并加强客机环境一致性与非 root 文件/属性只读隔离。

---

### English

#### Fixed & Improved
- **Linux VirGL Electron Text Rendering**: Enabled `VIRGL_USE_INTEGER=1` and `MESA_GL_VERSION_OVERRIDE=3.2COMPAT` (with updated `legal/THIRD_PARTY_NOTICES.txt`), fixing blank Electron text for `TRAE CN` and `ZCode 4.2.1` under default `virgl` hardware acceleration without `--disable-gpu`.
- **Linux Default DPI & Desktop Polish**: Lowered default DPI to `96` with synced scaling, switched the `XFCE4` panel clock to single-line `%m-%d %H:%M`, and fixed `Xwayland` readiness probing.
- **About Screen Safe-Area Insets**: Added `systemBars` + `displayCutout` insets so the About header clears the host status bar.
- **Linux Syscall & Distro Fixes**: Added HostBox read-only `/proc/sys/fs/inotify/*` fallbacks, stopped downgrading Linux `AF_NETLINK` `bind()`, preserved `tar` timestamps, and hardened Arch Linux `pacman` provisioning.
- **API 31, Audio & Graphics Stability**: Aligned API 31–32 Wi-Fi / Connectivity / Audio parcels with non-S16 PCM support; fixed presenter cold-connect races and black-frame overwrites, decoupled present locks, improved DLNA/cast A/V sync & prewarm, and tightened guest environment consistency and non-root VFS/property guards.

---

## [v0.11.0-m20] - 2026-12-29

### 中文

#### 新增与变更
- **正式版独立包名与品牌标识**：Release 版使用独立包名 `qing.agr.runtime`（应用名 `AGR`），与调试构建彻底隔离，避免覆盖测试数据。
- **公开仓库与联系信息更新**：「关于」页、隐私政策与用户协议统一指向 `https://github.com/AlbatrossHook/AGR` 与联系邮箱 `1109162935@qq.com`。
- **诊断统计与运行态可观测性增强**：补齐同步、文件描述符与关闭操作等细分统计，便于定位客机性能与资源异常。
- **Android 10~17 GSI 与 Linux 多发行版能力**：持续集成 UMK / HostBox 双引擎、Vulkan-First + Google ANGLE、多发行版 Linux Wayland 桌面、免 Root OCI/Docker、共享 Web 控制台、无线投屏与冷/热快照。

#### 修复与性能优化
- **图形与视频帧兼容性**：修复奇数宽度/偶数高度 YUV420 帧边缘写入、交错 NV12/NV21 stride 校验以及分离色度平面处理，新增原生 YUV420 零转换上传路径以降低 CPU 开销。
- **渲染管线与同步优化**：减少冗余同步栅栏复制、合并仅等待的空队列提交，并节流管线缓存周期性落盘。
- **进程与稳定性加固**：及时清理失效的实例槽位租约、优化后台高 CPU 进程回收策略、修复未固定 stub 在并发请求下被误淘汰的问题，并加强启动退出状态校验与异常日志截断保护。
- **Android 10–12（API 29–32）兼容修复**：补齐旧版定位服务接口声明以提升跨版本 GSI 兼容性。

---

### English

#### Added & Changed
- **Dedicated Release Package ID**: Release builds now use `qing.agr.runtime` (app label `AGR`), cleanly separated from debug builds.
- **Public Repository & Contact Info**: Updated About page, Privacy Policy, and User Agreement to point to `https://github.com/AlbatrossHook/AGR` and `1109162935@qq.com`.
- **Enhanced Runtime Diagnostics**: Added finer-grained sync/descriptor/close statistics for diagnosing performance and resource issues.
- **Full Dual-Engine & Multi-OS Feature Set**: Includes UMK / HostBox engines, Vulkan-First + Google ANGLE graphics, multi-distro Linux Wayland desktops, rootless OCI/Docker, shared Web Console, wireless cast, and cold/live snapshots.

#### Fixed & Improved
- **Graphics & YUV Frame Handling**: Fixed odd-width/even-height YUV420 edge writes, interleaved NV12/NV21 stride validation, and disjoint chroma plane handling, plus added a native zero-conversion YUV420 upload path.
- **Rendering & Fence Efficiency**: Eliminated redundant sync fence duplicates, coalesced empty wait-only queue submits, and throttled periodic pipeline cache flushes.
- **Lifecycle & Stability**: Evicted stale VM slot leases, improved reclamation of sustained high-CPU background apps, prevented eviction of in-flight unpinned stubs, and hardened exit monitoring and log truncation checks.
- **API 29–32 Compatibility**: Declared legacy GNSS interface compatibility for older Android GSIs.
