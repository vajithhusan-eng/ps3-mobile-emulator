# Improvement Plan (realistic, actionable)

## Reality constraint (do not violate)
- PS3 emulation is limited by **Cell (PPU+SPUs) + RSX + Vulkan driver + thermals/RAM**. No software change can make a Samsung A14 5G / 4GB Mali budget phone run PS3 games playably.
- The “make impossible possible” path is: **use ARMSX3/RPCS3 core + target flagship ARM64 (8 Gen 2+/12GB) + optimize per game + be honest about T0 devices**.
- Never bundle PS3 firmware/games/keys. Keep GPL-2.0 compliance for any ARMSX3/RPCS3-derived distribution.

## 1) App upgrades (this repo / Android frontend)
- **Device gate (T0-T3)**: detect ABI, RAM, Vulkan level, GPU/SoC, sustained perf hint; block gameplay on T0 with Companion Mode.
- **Setup wizard**: firmware import (user-provided `PS3UPDAT.PUP`), game import (ISO/PKG/folder), storage permission, legal acknowledgement.
- **Game library UX**: cover art, region/serial, last played, per-game config, compatibility badge (Nothing/Intro/Ingame/Playable).
- **Controls**: virtual pad editor + Bluetooth controller mapping, per-game profiles, deadzones, rumble toggle.
- **Performance overlay**: FPS, frametime, CPU/SPU load, temp/throttle warning, RAM usage.
- **Crash/diagnostics**: capture logs, last config, device tier, export zip; “safe mode” boot (default settings).
- **Updater/source links**: official ARMSX3/RPCSX releases, changelog, known-issues.

## 2) Stability fixes (high value)
- Safe defaults by tier (resolution 720p/480p, frame limit, conservative SPU threads).
- Shader cache persistence + clear-cache action.
- Per-game config auto-apply (from tested profiles).
- Fail-soft on missing firmware/game format errors (clear messages, no crash).
- Background save-state/metadata writes; never block UI thread.
- Thermal guard: warn/pause when sustained throttling detected.

## 3) Core improvements (ARMSX3/RPCS3-based) — where real gains come from

### PPU (PowerPC -> ARM64)
- Profile-guided LLVM tuning for ARM big cores (Cortex-X/A7x) and correct scheduling per SoC.
- Reduce recompilation stutter: persistent PPU cache, precompile on import (optional).
- Fast-path common PPU patterns (atomics, syscalls, vector ops).

### SPU (the main PS3 bottleneck)
- Improve SPU LLVM codegen and occupancy on mobile big.LITTLE.
- SPU thread affinity/scheduling policy per device tier (avoid little cores for hot SPU).
- Accurate-vs-fast modes per game (SPU relaxed/accurate reservations, SPU loop detection).
- Investigate hybrid SPU interpreter for tiny blocks + recompiler for hot blocks (reduce compile overhead).

### RSX (graphics -> Vulkan)
- Vulkan pipeline cache persistence and pre-warming.
- Async shader compilation / shader-compile skip heuristics where safe.
- Resolution scaling, FSR/upscaling, frame skip option (user-controlled).
- Driver-specific workarounds (Adreno Turnip/Mesa, MaliSX2) and feature gating.
- Reduce redundant state changes/draw submissions; batch where possible.

### Memory/IO
- Faster asset streaming and file IO for PKG/ISO.
- Reduce RAM peaks (texture/cache budgets by tier; 8GB devices need strict caps).

## 4) Techniques to borrow from other emulators (conceptually, license-safe)

| Emulator | Technique to study | Apply to PS3 mobile |
|---|---|---|
| **PPSSPP** | Frameskip, skip buffer effects, software renderer fallback, per-game hacks, fastmem | Per-game speed hacks/toggles; safe fallbacks |
| **Dolphin** | Ubershaders/async shader compile, hybrid ubershader mode, GPU texture decode | Reduce shader stutter on Vulkan mobile |
| **AetherSX2/NetherSX2** | Underclock/EE cycle rate, skip duplicate frames, per-game settings DB, Vulkan/OpenGL toggle | "Cycle/clock" style knobs, per-game DB, frame pacing |
| **PCSX2** | MTVU-style threading concepts, GS hacks, gameindex DB | SPU/PPU scheduling experiments; game DB |
| **Yuzu/Sudachi/Citron (Switch)** | Turnip driver packs, async GPU, accuracy levels, GPU accuracy tiers | Driver manager + accuracy/perf tiers |
| **Flycast/Redream** | Per-game profiles, conservative defaults, sync/unsync modes | Auto profiles for unstable titles |
| **Citra/Lime3DS** | Shader cache, layout options, resolution scaling | Cache + mobile-friendly layout |

*Note:* borrow ideas, not incompatible code. Respect each project’s license (GPL/LGPL/MIT/etc.).

## 5) "New principle algorithm" R&D backlog (measured experiments, not magic)

These are hypotheses to prototype behind flags and benchmark on the same device/game:

1. **Profile-Guided SPU Scheduling (PGSS):** record SPU block hotness + DMA waits per game; schedule hot SPUs on big cores, pin IRQ-light SPUs, reduce migrations.
2. **Hybrid Block Translation:** interpret first N executions of cold SPU/PPU blocks, JIT only hot blocks above threshold; cuts compile time/stutter on low-RAM devices.
3. **Predictive Shader Prewarm:** precompile likely RSX shader variants during load screens using previous-run signatures.
4. **Frame-Timing Elasticity:** present duplicate-frame skip + controlled frame pacing when emu speed < 100% to keep input/audio stable (AetherSX2-style “skip presenting duplicate frames” analogue).
5. **Approximation Tier for Non-critical Effects:** optional "mobile fast" mode that relaxes non-visible accuracy (certain post effects/resolution) per-game while keeping gameplay logic accurate.
6. **Thermal-Aware Dynamic Scaling:** monitor skin/temp/throttle; step resolution/clock limits down before hard throttle.

Each experiment must have: baseline FPS/frametime/temps/crash rate, device, game, settings, and pass/fail.

## 6) What can be made "possible" (realistic targets)
- **Possible now:** stable companion app on all phones; honest device gating; better UX for ARMSX3 users.
- **Possible with engineering:** smoother flagship gameplay for selected titles (Skate 3/Catherine-class), fewer crashes, less stutter.
- **Not possible now:** full PS3 library on all mobiles; playable PS3 on A14 5G-class hardware.

## Next implementation steps
1. Finish/verify debug APK artifact for companion app.
2. Build upstream ARMSX3 on SDK/NDK host; run on flagship device.
3. Add device-tier gate + setup wizard + log export in app.
4. Create per-game profile JSON schema and seed with known ARMSX3-compatible titles.
5. Upstream/fork core experiments behind feature flags (SPU scheduling, shader prewarm).
