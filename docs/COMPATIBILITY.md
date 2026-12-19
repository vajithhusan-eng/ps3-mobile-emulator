# Device Compatibility (PS3 Mobile)

## TL;DR
- **Playable PS3 on Android = high-end ARM64 devices only, and still experimental.**
- **Samsung Galaxy A14 5G = NOT supported for PS3 gameplay.** It may run the companion/checker UI, not PS3 games.

## Reference device: Samsung Galaxy A14 5G

| Spec | SM-A146P (Dimensity, US/common) | SM-A146B (Exynos, India/other) |
|---|---|---|
| SoC | MediaTek Dimensity 700 (7nm) | Exynos 1330 (5nm) |
| CPU | 2x Cortex-A76 @2.2GHz + 6x A55 @2.0GHz | 2x Cortex-A78 @2.4GHz + 6x A55 @2.0GHz |
| GPU | Mali-G57 MC2 | Mali-G68 MP2 |
| RAM | 4/6GB LPDDR4X | 4/6/8GB |
| Android | 13+ (One UI) | 13+ (One UI) |
| 3D perf class | Entry-level (~8fps GFX-class / WL Extreme ~327 class) | Entry-level-low (WL Extreme ~365 class) |

**Verdict:** far below the floor needed for current Android PS3 emulation. ARMSX3 struggles on Snapdragon 8 Gen 2 (flagship 2023) for many titles; A14 is multiple tiers lower in CPU, GPU, RAM, thermals, and driver headroom. **Do not advertise PS3 gameplay support for A14 5G.**

## Support tiers (gameplay)

> These tiers describe *PS3 emulation gameplay* feasibility (ARMSX3/RPCS3-Android-class). The companion UI targets all Android 10+ ARM64 phones.

| Tier | Minimum / example | Expected result |
|---|---|---|
| **T0 - Not supported (gameplay)** | A14 5G, Helio G-series budget, SD 6xx/4xx, 4GB RAM, weak Mali | App/companion only. PS3 games will not boot/playably run. |
| **T1 - Experimental / light only** | SD 845/865/870, Dimensity 8000-ish, 8GB, Adreno 6xx/Mali G57+ | Some lightweight 2D/simple 3D titles may boot; expect crashes/slowdowns/heat. |
| **T2 - Playable for select titles** | SD 8 Gen 1/2, Dimensity 9200, 12GB, good cooling | Select games playable with tweaks; many still broken/slow. |
| **T3 - Best current mobile target** | SD 8 Gen 3 / 8 Elite / newer, 12-16GB, active cooling | Broadest current compatibility/perf; still not “full PS3 library.” |

## Minimum for real emulator build (ARMSX3 baseline)
- Android 10+ (Android 13+ recommended)
- ARM64 (armv8.1+)
- Vulkan 1.1 capable GPU/driver
- 8GB RAM minimum (light titles) / 12GB recommended
- Snapdragon 8 Gen 2+ / equivalent recommended for real gameplay
- Storage space for firmware + decrypted game dumps

## Practical guidance
- Use **ARMSX3** for active PS3 Android emulation attempts.
- Use custom Turnip/Mali drivers where supported (Snapdragon/Adreno mostly).
- Expect shader compilation stutter, heat, and per-game config.
- Budget phones should use this project’s **companion mode** only.
