# Roadmap

## Phase 0 — Research & foundation (this session)
- [x] Confirm PS3-on-Android reality (RPCS3 no official Android; ARMSX3/RPCSX-UI-Android exist).
- [x] Confirm A14 5G capability verdict (not playable).
- [x] Create project workspace + honest docs.
- [ ] Bootstrap upstream ARMSX3 source (optional, large).

## Phase 1 — Upstream emulator base
- [ ] Clone ARMSX3 (`scripts/bootstrap_upstream.sh`).
- [ ] Build upstream Android app (NDK + CMake + Gradle) on a dev machine with Android SDK/NDK.
- [ ] Verify stock ARMSX3 build installs on a flagship test device.
- [ ] Record build toolchain versions (NDK, CMake, Java, LLVM).

## Phase 2 — Product/UX layer
- [ ] Add device-tier detector (SoC/GPU/RAM/Vulkan/ABI) -> T0-T3.
- [ ] Gate gameplay behind T1+; show companion mode on T0 (A14 class).
- [ ] Setup wizard: firmware import, game import, legal notice.
- [ ] Per-game profile defaults (resolution, driver, frame limit).
- [ ] Controller mapping UX (virtual + Bluetooth) and save-state UX.

## Phase 3 — Compatibility & performance
- [ ] Track upstream ARMSX3 releases/patches.
- [ ] Curate tested game list with device tier + settings.
- [ ] Add crash/log export and performance overlay.
- [ ] Validate on SD 8 Gen 2/3 device; document A14 as unsupported for gameplay.

## Phase 4 — Release hygiene
- [ ] GPL-2.0 compliance for any distributed fork binary (source offer, notices, modified-files list).
- [ ] CI: lint/build (where SDK available).
- [ ] Signed release APK + checksums + source tag.
- [ ] Clear README/play-store text: "experimental, flagship-only gameplay, no BIOS/games included".

## Non-goals
- From-scratch Cell/RSX emulator core.
- PS3 gameplay on A14/budget 4GB phones.
- Bundled firmware/games or piracy features.
