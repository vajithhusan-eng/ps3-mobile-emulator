# Blockers and Fixes (RPCS3 / ARMSX3 / EmuCoreC research)

This maps the real blockers for "PS3 emulator on Android" to concrete fixes found in upstream projects.

## Sources compared (local clones)
- `upstream/RPCS3` — official desktop PS3 emulator (no Android port). Baseline correctness/reference.
- `upstream/ARMSX3` — Android ARM64 RPCS3 port (GPL-2.0), active. Adds Android/Vulkan/ARM fixes.
- `upstream/EmuCoreC` — Android RPCS3 fork (GPL-2.0) that integrates RPCS3 + ARMSX3 snapshots (`RPCS3 47599599a4`, `ARMSX3 284b8c06b2`) and adds Android product fixes/UI.

## Hard blocker (cannot be "fixed" by code)

| Blocker | Why | Impact |
|---|---|---|
| **PS3 Cell/RSX compute demand** | PS3 = PPU + 6 SPUs (local-store/DMA, parallel) + RSX. Needs strong ARM64 big-core IPC, RAM bandwidth, Vulkan driver quality, 8-12GB RAM, sustained thermals. | Samsung A14 5G (Dimensity 700 / Exynos 1330, Mali-G57/G68, 4-6GB) is **not playable**. Code cannot create missing CPU/GPU/thermal headroom. |

## Fixable/mitigable blockers (real engineering)

| Blocker | Symptom | Fix / mitigation | Where seen |
|---|---|---|---|
| **Android SIGSEGV / ART signal chain vs RSX page protection** | Crashes on first frame/FMV when RSX write-tracking uses `mprotect`; ART intercepts SIGSEGV before RPCS3 handler. | Do not apply real `mprotect` page protection on Android for RSX tracking; use explicit invalidation (`rsx::g_access_violation_handler` for written ranges, e.g. cellVdecGetPicture) / `mm_protect_immediate` strategy; keep logical texture-cache state. Add crash handler/backtrace log. | EmuCoreC v0.0.3 tag notes (`mm_protect` no real protect on Android, blit no PROT_NONE on Android, cellVdec invalidation, crash log/backtrace). EmuCoreC has `mm_protect_immediate` + tests. |
| **Vulkan surface lost / OUT_OF_DATE on Android lifecycle** | Black screen / RSX thread death when app backgrounds/rotates or surface recreated (`VK_ERROR_SURFACE_LOST_KHR`, `VK_ERROR_OUT_OF_DATE_KHR`). | Rebuild swapchain/surface; drop frame and retry (bounded); never spin/die. | ARMSX3 `VKPresent.cpp` handles `VK_ERROR_SURFACE_LOST_KHR`/`OUT_OF_DATE_KHR` with recovery. EmuCoreC v0.0.3 fixed startup surface-lost crash. |
| **Shader/pipeline stutter** | Stutter on first use / shader compile. | Persistent pipeline/shader cache, prewarm, async compile where safe, skip redundant state changes. | RPCS3/ARMSX3 general path; mobile needs aggressive caching. |
| **PPU/SPU JIT overhead & scheduling** | Long first boot, stutter, poor big.LITTLE utilization. | Persistent PPU/SPU caches, precompile, ARM64 LLVM tuning, big-core affinity for hot SPU/PPU threads, relaxed-SPU options per game. | EmuCoreC v0.0.2 improved first/subsequent launches via PPU/SPU module compilation optimization + caches. ARMSX3 1.7+ LLVM 23 ARM tuning. |
| **GPU driver incompatibility (Adreno/Mali)** | Graphical glitches/crashes/slowdowns. | Custom Adreno Turnip/Mesa driver loader; MaliSX2 path where supported; OpenGL backend fallback. | ARMSX3 (Turnip/MaliSX2). EmuCoreC v0.0.5 added OpenGL backend + custom Adreno drivers. |
| **Game-specific RSX/cell bugs** | Per-title broken graphics/boot/crash. | Per-game config profiles, patches, upstream RPCS3 fixes, canary patches. | ARMSX3 canary patches; EmuCoreC per-game profiles + patch install support. |
| **Audio/backend device changes** | Crash/freeze when Bluetooth headset connected etc. | Robust audio backend reinit/error handling. | EmuCoreC v0.0.3 fixed Bluetooth headphones/audio backend crashes. |
| **Bad UX for setup** | Users fail firmware/game install, wrong format. | Firmware download from official Sony URL, PKG/ISO/RAP/EDAT install, safe archive extraction, clear errors. | EmuCoreC app features. |
| **No observability** | "It crashed" with no data. | Crash log with signal/fault addr/thread/backtrace; FPS/frametime overlay; log export. | EmuCoreC v0.0.3 crash logs/backtraces + performance overlay. |

## Best base to build on (decision)

For a real Android PS3 emulator product (not the companion), use **EmuCoreC/ARMSX3 lineage**, not a from-scratch core:

1. **EmuCoreC** — most "product improved" Android fork: RPCS3+ARMSX3 integrated, OpenGL fallback, per-game profiles, firmware/catalog/save/trophy UX, patch install, crash logs, PPU/SPU cache optimizations, custom Adreno drivers. Good reference for app+core integration.
2. **ARMSX3** — active RPCS3 Android ARM64 port; strong ongoing core/perf updates (LLVM ARM tuning, SPU/RSX fixes, driver support). Good reference for core performance.
3. **RPCS3 upstream** — source of truth for accuracy fixes; merge/cherry-pick relevant changes.

Our repo's role: companion/checker app + docs + build/bootstrap bridge to the real core; do not claim A14 gameplay.

## "Improved version" strategy
- Track/merge upstream RPCS3 accuracy fixes.
- Port Android lifecycle/signal/mprotect fixes proven in EmuCoreC/ARMSX3.
- Keep per-game profiles (safe defaults, then opt-in speed hacks).
- Gate by device tier (T0 no gameplay, T1+ experimental).
- Measure every change (FPS, frametime, temp, crash) on fixed device/game.
