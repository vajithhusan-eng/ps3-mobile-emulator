# Architecture

## Goal
Deliver a PS3-on-Android experience with AetherSX2/PPSSPP/Dolphin-style UX, while being honest about device limits.

## Two tracks

### 1) Emulator track (real PS3 gameplay, flagship-tier)
**Base:** fork/track [ARMSX3](https://github.com/ARMSX2/ARMSX3) (RPCS3 ARM64 Android port, GPL-2.0).

Components (inherited from RPCS3/ARMSX3):
- PPU/SPU recompilers (LLVM/JIT, ARM64)
- RSX -> Vulkan renderer
- PS3 system module HLE, ELF/PKG loaders, VFS
- Firmware install + game library
- Android frontend (Kotlin/Java) + native bridge (NDK/CMake)
- Custom GPU driver loading (Adreno Turnip/Mesa), settings, overlays

Work we add on top:
- device-tier gate/warnings (detect RAM/SoC/Vulkan/GPU)
- A14-safe companion mode
- curated per-game config presets
- setup wizard (firmware, dump guide, storage)
- crash/log export

### 2) Companion track (runs on all Android phones)
A lightweight Android app mode/library that works even on budget devices:
- device capability scan (RAM, GPU, Vulkan, ABI, storage)
- compatibility verdict + "why not playable" explanation
- official source/build links (ARMSX3/RPCSX)
- legal setup guide (firmware + own dumps)
- controller mapping reference / news/status

This ensures the product is useful on Samsung A14 5G without lying about gameplay.

## Data/UX flow
1. Launch -> detect device tier.
2. If T1-T3: show emulator + game library.
3. If T0 (A14-class): show companion mode (compat report, setup guides, supported-device advice) and block misleading "play" expectations.
4. Firmware install (user-provided PUP) -> game import (user-owned dump) -> per-game profile -> play.

## Key technical constraints
- ARM64 only for real emulation.
- Vulkan driver quality is decisive (Adreno best on Android).
- 8GB RAM minimum; 12GB+ recommended.
- Thermal throttling dominates sustained play on phones.
- Per-game compatibility varies; no "all games" claim.
