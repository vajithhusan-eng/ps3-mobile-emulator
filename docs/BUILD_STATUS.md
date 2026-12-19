# Build Status (2026-12-19)

## What is built in this repo now
- `app/` — Flutter Android **Companion/Checker** app (works on all Android phones incl. A14 5G).
  - Detects device tier (T0-T3) via native Kotlin channel (`MainActivity.kt`): ABI, RAM, SDK, Vulkan, model/hardware.
  - Shows honest verdict: A14/budget = T0 (no PS3 gameplay), flagship = experimental emulator track.
  - Includes legal setup guidance and official ARMSX3/RPCS3 links.
  - Verified: `flutter analyze` clean, `flutter test` pass, debug APK build attempted locally.

## Real emulator core (the "way")
- `upstream/ARMSX3/` — cloned from `https://github.com/ARMSX2/ARMSX3` (GPL-2.0, RPCS3-based Android ARM64 port). This is the actual PS3 emulator core.
- Building it requires Android NDK r27+, CMake, Ninja, and the full ARMSX3 build steps (see `upstream/ARMSX3/README.md`).
- ARMSX3 produces `libarmsx3-core.so` (large native lib) + Android APK via Gradle.

## Why not "PS3 on A14 5G" (impossible to fake)
- PS3 = Cell (PPU+SPUs) + RSX; requires heavy recompilation + Vulkan translation.
- ARMSX3 min practical: ARM64, 8GB RAM, SD 845+/Mali G57+ for *light* games; recommended SD 8 Gen 2+ / 12GB.
- A14 5G (Dimensity 700 / Exynos 1330, Mali-G57/G68, 4-6GB) is below that floor. No software-only fix makes it playable.

## The workable path forward
1. **Ship companion app now** (all phones) — honest device check + setup + links.
2. **Build ARMSX3 upstream APK** on a machine with full NDK/SDK for flagship testing.
3. **Fork ARMSX3 UI** or embed core bridge into this app for a unified branded product.
4. **Optimize per-device**: Turnip/custom drivers (Adreno), per-game configs, frame skip/resolution scaling, shader cache — within ARMSX3/RPCS3 limits.
5. **Never claim A14 gameplay**; gate emulator mode to T1+ devices.

## Local toolchain observed
- Flutter 3.47.6 / Dart 3.13.5 (snap)
- Java 17 (`/home/vajith-husan/tools/jdk17/jdk-17.0.2`)
- Android SDK at `/home/vajith-husan/Android/sdk` (platforms android-35, ndk 28.0.13004108, cmake 3.22.1)
- `ANDROID_HOME` env was mispointed to `/home/vajith-husan/Development/android-sdk` (missing); build must export correct SDK/JAVA_HOME.
