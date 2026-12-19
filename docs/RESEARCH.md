# Research Notes (2026-12-19)

## Question
Can we build a PS3 emulator Android app that plays PS3 games freely on all digital mobiles (e.g., Samsung A14 5G), like AetherSX2/PPSSPP/Dolphin?

## Findings

### PS3 emulation status
- **RPCS3 (official, desktop):** no Android/iOS port, no plans. RPCS3 team has publicly declined Android support (Android Authority 2024-12-10; GitHub RPCS3/rpcs3#14814 locked "we will not work on a version of rpcs3 for Android"; 2026 X reply). Cited: maintainer interest, weak mobile SoCs/thermals, bad Android Vulkan drivers, ARM maturity, touch UX, support burden/scams.
- **ARMSX3 (active Android port):** `ARMSX2/ARMSX3` (GPL-2.0) is an RPCS3-based ARM64 Android port by ARMSX2 team (jpolo1224 + Whatcookie). Actively maintained (v1.9.x, Dec 2026). Real but experimental; select titles show limited playability on flagship-class hardware (e.g. Skate 3/Catherine reports on SD 8 Gen 2 / X300 Ultra class; v1.9 improved EA Sports CPU usage). Play Store listing states min 8GB RAM / SD 845-class for light games, recommended SD 8 Gen 2+ / 12GB.
- **RPCSX-UI-Android (DH lineage):** GPL-2.0, fork/continuation of RPCS3-Android. Alpha; core update pace slowed in 2026 per community reporting.
- **aPS3e:** avoid as base due to 2025 GPL/source/trust controversy and Termux-wrapper reports.

### Why PS3 is harder than PS2/PSP/GC
PS3 Cell BE = 1 PPU + SPUs (local store/DMA, parallel workloads) + RSX GPU. Requires accurate PPU/SPU recompilation and RSX->Vulkan translation with timing. Much higher CPU/single-thread and driver demands than PPSSPP (PSP), Dolphin (GC/Wii), or AetherSX2 (PS2).

### Samsung A14 5G feasibility
- SM-A146P: Dimensity 700, 2xA76@2.2 + 6xA55, Mali-G57 MC2, 4/6GB.
- SM-A146B: Exynos 1330, 2xA78@2.4 + 6xA55, Mali-G68 MP2, 4/6/8GB.
- Entry-level 3D performance; far below current PS3-on-Android practical floor. **Verdict: not playable for PS3 games.**

### Decision
Defaulted (on `START` with no option) to **A+D**:
- **A:** Real emulator track based on ARMSX3 fork/upstream (GPL-2.0 compliant), flagship-tier gameplay only.
- **D:** Companion/device-check/docs track that is useful on all Android phones including A14 5G, with honest no-gameplay verdict for unsupported tiers.

## Sources (primary)
- https://github.com/ARMSX2/ARMSX3
- https://github.com/RPCSX/rpcsx-ui-android
- https://github.com/RPCS3/rpcs3/issues/14814
- https://www.androidauthority.com/rpcs3-ps3-emulator-arm-android-3507288/
- https://www.androidauthority.com/armsx3-ps3-emulator-android-3695792/
- https://www.androidauthority.com/armsx3-ps3-emulator-ea-sports-games-3747578/
- https://www.androidauthority.com/aethersx2-ps2-emulator-3088419/
- https://github.com/AetherSX2/AetherSX2
- https://rpcs3.net/ (project context)
- Device specs: GSMArena/Notebookcheck/NanoReview/UL (A14 5G Dimensity 700 / Exynos 1330)
