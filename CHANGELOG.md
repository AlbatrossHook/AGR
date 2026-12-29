# Changelog / 更新日志

所有公开 Release 版本的用户可见变更记录于此（格式参考 [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)）。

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
