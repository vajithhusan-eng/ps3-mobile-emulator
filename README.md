# PS3 Mobile Emulator (Android)

An open-source **Android PS3 emulation project** built around the real, active PS3-on-Android path: **[ARMSX3](https://github.com/ARMSX2/ARMSX3)** (RPCS3-based, ARM64, GPL-2.0) — plus a companion "all-mobiles" compatibility/device-check layer.

> **Honest status:** This is **not** a from-scratch PS3 emulator and it **cannot** make PS3 games playable on low-end phones. PS3 emulation is experimental and currently practical only on high-end ARM64 devices. **Samsung Galaxy A14 5G and similar budget phones are not supported for playable PS3 gameplay** (see [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md)).

## What this project is

- **Emulator track (real gameplay):** an ARMSX3/RPCS3-based Android emulator fork track (ARM64, Vulkan). Goal: AetherSX2/PPSSPP/Dolphin-like UX for PS3 where hardware allows.
- **Companion track (works on all Android phones):** device capability check, compatibility guidance, setup wizard, legal/firmware instructions, and links to official builds/sources — so every device (including A14 5G) gets a useful, honest app experience.

## What this project is NOT

- Not a promise of "PS3 games on all phones."
- Not a BIOS/game piracy distribution. You must supply **your own PS3 firmware** (`PS3UPDAT.PUP` from Sony) and **legally owned game dumps** (ISO/PKG).
- Not affiliated with Sony, RPCS3, or ARMSX3.

## Reality check (why PS3 is hard)

PS3 uses the **Cell Broadband Engine** (1 PPU + SPUs with local-storage/DMA) + **RSX GPU**. Emulation requires PPU/SPU recompilation and RSX-to-Vulkan translation with tight timing — far heavier than PS2/PSP/GameCube. Official RPCS3 has no Android port; Android PS3 is currently driven by community ARM64 ports (ARMSX3/RPCSX-UI-Android).

## Device support (summary)

| Tier | Example | PS3 gameplay |
|---|---|---|
| Flagship (recommended) | Snapdragon 8 Gen 2/3/Elite, 12GB+ | Experimental / some titles playable |
| Upper-mid | SD 8+ Gen 1 / 888 / Dimensity 9000 class, 8-12GB | Light titles only, unstable |
| Budget / A14 class | **Samsung Galaxy A14 5G** (Dimensity 700 / Exynos 1330, Mali-G57/G68, 4-6GB) | **Not playable (not supported for gameplay)**. Companion/compat features only. |

Full matrix: [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md).

## Project layout

```
docs/
  COMPATIBILITY.md   # device-tier matrix + A14 5G verdict
  LEGAL.md           # firmware/dumps/GPL compliance rules
  ARCHITECTURE.md    # how the emulator + companion tracks fit together
  ROADMAP.md         # phased plan
  SETUP.md           # dev setup & upstream bootstrap
scripts/
  bootstrap_upstream.sh  # clones ARMSX3 upstream (real emulator base)
```

## Quick start (research/dev)

```bash
# read the plan
sed -n '1,160p' docs/ROADMAP.md

# (optional) fetch the real emulator base (large clone)
./scripts/bootstrap_upstream.sh
```

## Legal / compliance

- PS3 firmware and games are **not** included. Users must dump/provide their own legally owned content.
- Emulator core track is based on RPCS3/ARMSX3 lineage: **GPL-2.0** obligations apply to distributed binaries/source modifications. See [docs/LEGAL.md](docs/LEGAL.md).

## Credits / upstream

- [RPCS3](https://rpcs3.net/) — the foundational PS3 emulator (desktop).
- [ARMSX3](https://github.com/ARMSX2/ARMSX3) — Android ARM64 RPCS3 port (active base).
- [RPCSX-UI-Android](https://github.com/RPCSX/rpcsx-ui-android) — DH/RPCSX Android UI lineage.

## License

Project documentation/scripts in this repo: MIT (see [LICENSE](LICENSE)). Any ARMSX3/RPCS3-derived emulator code pulled in via upstream remains under its original **GPL-2.0** license.
