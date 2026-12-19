# Dev Setup

## Prerequisites (for building the real emulator track)
- Linux/macOS host (this workspace is Linux)
- Java 17+ (present)
- Android SDK (`ANDROID_HOME` set) + NDK + CMake
- Git, Python 3, Ninja
- ~20GB+ disk for ARMSX3/RPCS3 source + build outputs
- A flagship ARM64 Android device for meaningful gameplay testing

## Bootstrap upstream (real emulator base)

```bash
./scripts/bootstrap_upstream.sh
```

This clones `https://github.com/ARMSX2/ARMSX3` into `upstream/ARMSX3` (gitignored). It is the real RPCS3-based Android port.

## Build (after bootstrap)
Follow ARMSX3's own build instructions in `upstream/ARMSX3/` (Android/Gradle/NDK). Exact toolchain versions should be recorded when first successful build is made.

## Companion-only dev
The companion/device-checker track can be developed as a normal Android app without the full emulator core, and can run on all Android phones including Samsung A14 5G.
