# D3D12 Pascal Compute & Mesh-Shader Layer (v1.0-pascal-meshemu-layer)
Tuned for NVIDIA GTX 1080 Ti (11 GB) & AMD Ryzen 5 5600G (6C/12T)

## Custom Additions in v1.0-pascal-meshemu-layer
- Fast near-field mip promotion (WATCH_FRAMES=2, 1500 us budget) + immediate SRV cache invalidation to prevent black/water ground artifacts.
- Complete-texture mip guard (mips.rs) + startup-locked tessellation toggles (When::Start) + GlobalTableGate & D16_S8 headlight bias.
- Balanced shadow cascades (LARP_SKIP_SHADOW_MESH=0 + LARP_TILED_SHADOWS=stripped) & portable default Roaming paths in Run-Pascal.cmd.
- Daytime secondary-display emissive divisor set to 0x2600_0000 (/3072) with LARP_EXP_AMBIENT_CLEAN=1.
- Driving-speed streaming control (LARP_STREAM_SPEED_RULE=soft) + DirectStorage FIFO barrier priority & shield.
- Runtime script stability guards (+0x3de5030 & +0x4aad563) & local shadow 8x8 tile barrier fix.
- Indirect mesh-shader conversion batches doubled (JOBS=512, compact 4-source root signature) + 11 GB VRAM shared pool.
- Measured on GTX 1080 Ti + Ryzen 5 5600G (1080p, XeSS Balanced + XeSS FG 2x, 25,758-shader cache): 24.2-26.3 base FPS (48.3-54.3 presented FPS), 38.6-41.2 ms median frame time.

---
# D3D12-Pascal-Layer (Custom Mod Build â€” GTX 1080 Ti & Ryzen 5 5600G Tuned)

## Acknowledgments & Original Creators

Full credit and sincere thanks go to the original authors and maintainers whose work makes this project possible:

- **skuza & D3D12-Pascal-Layer contributors** â€” creators and maintainers of upstream **D3D12-Pascal-Layer** (Primary Git: `git.D3D12-Pascal-Layer.build/skuza/D3D12-Pascal-Layer` Â· Mirror: `git.gtahub.st/skuza/D3D12-Pascal-Layer` Â· v0.9.1 Release Notes), the high-performance Xbox Series compatibility layer and launcher for PC.
- **CheatoOfficial & D3D12-Pascal-Layer contributors** â€” maintainers of **CheatoOfficial/D3D12-Pascal-Layer**, which unifies D3D12-Pascal-Layer's CPU/GPU optimizations with full NVIDIA Pascal (GTX 10) support.
- **cicicitroen & pascal-gtx10 contributors** â€” creators of **cicicitroen/pascal-gtx10**, which pioneered mesh-shader emulation (`meshemu`), indirect-light stand-in, clean ray misses, and Pascal-specific shader lowering.
- **larpcity & larp contributors** â€” authors of **larpcity/larp**, the foundational open-source Xbox Series compatibility layer (`GPL-3.0-or-later`).
- **Additional upstream & community contributors:** **JamieTheAnything** (`meshemu`), **AMRIATO**, **VIctory-Hydra** (`ToLIManl`), **beloooo**, **avatarmanz**, **Omnicrash** & **Swordpdf** (`MVFG`), **Marvisak** (`VIctory`), **ivall** (`XCL`), **TrustNo1** (`Darner`), **roystonfernz21** (`CNF-larp-GTA-6`), **gamingwithhomie**, **outcome** (`VI-Ultrawide`), **dashdogy** (`MFG-Unlocker`), **SpaYco** (`OceanDrive`), **GIMZZY**, **LinkoArts** & **ka1qux** (`clancy-larp` script guards), **Jarvis-69**, and **bogdy** (`LARP_STREAM_SPEED_RULE`).

---

## What Changed in This Custom Build (`v1.0-pascal-meshemu-layer`)

- **In D3D12-Pascal-Layer 0.9.16, 10 internal stability and safety patches were integrated from the official upstream branch (v0.9.0-rc.1), with no intended visual or FPS changes:**
  1. **#140 â€” Split barriers (upstream#4719):** Preserves split barrier halves when the barrier merging pass is disabled.
  2. **#141 â€” Saturating arithmetic on sparse buffers (upstream#4762):** Prevents overflows when calculating sparse buffer memory ranges.
  3. **#142 â€” Early cleanup when reallocating large blocks (upstream#4763):** Removes a reallocated large block entry before internal reallocation frees it, preventing dangling references.
  4. **#143 â€” Clean unmapping on mid-range page failures (upstream#4871):** Rolls back and unmaps previously joined spans if a memory page mapping fails mid-way.
  5. **#144 â€” Fallback controller icon (upstream#4704):** Keeps the default controller icon visible when a remapped key sprite is missing.
  6. **#145 â€” Division-by-zero guards (upstream#4715):** Retains legacy zero checks in constant-scaled reciprocal operations inside shaders.
  7. **#146 â€” u64 sum for vertex ranges (upstream#4760):** Computes rectangular vertex range sums in 64-bit integers (`u64`) before bounds checking to prevent overflows.
  8. **#147 â€” Descriptor table bounds protection (upstream#4761):** Guards descriptor table carry-over when the received list is shorter than expected.
  9. **#148 â€” 48-bit DRED fault addresses (upstream#4764):** Reads 48-bit DRED page-fault addresses with proper sign extension for GPU crash diagnostics.
  10. **#149 â€” Warm pipeline manifest (upstream#4759):** Keeps the compiled pipeline manifest hot in memory when toggling settings at runtime without reloading it.

- **Custom improvements ported from upstream D3D12-Pascal-Layer v0.8.1, v0.9.0 & v0.9.1 (CPU, I/O, Stability & Pascal GPU):**
  - **Adaptive Smooth Frame Pacing (`PR #2566` from upstream v0.9.0, `framepace.rs` / `frame.rs`):** Levels frame intervals (`LARP_FRAME_PACING=1` by default) to smooth out 1% and 0.1% lows on 6-core/12-thread CPUs (such as the Ryzen 5 5600G), automatically yielding flip ownership whenever Frame Generation (`XeSS FG` or `MVFG`) is active.
  - **DirectStorage FIFO draining, queue shield & decompression optimizations (from upstream v0.9.0 & v0.9.1, `dstorage.rs` / `inflate_cache.rs` / `store.rs` / `larp-deflate`):** Groups destination range checks into 32-entry blocks (`O(1)` lookup), skips empty worker wake-ups on queues with no pending reads, drains realtime ring queues in submission (FIFO) order (`LARP_DSTORAGE_BARRIER_PRIO=1`), protects waiting-read workers (`LARP_DSTORAGE_SHIELD=1`), and enables `zlib_uninit` decompression.
  - **High-speed driving streaming rate control (from upstream v0.9.1, `apps/larp/src/hooks/stream_speed.rs` / `larp-game/src/hooks.rs`):** Adds `LARP_STREAM_SPEED_RULE=soft` (`rva: 0x4FC_AB50`) to throttle rising texture band requests gracefully under memory or queue pressure while driving fast, eliminating hitching spikes (>100 ms).
  - **Story mission script crash guards (from upstream v0.9.1, `crates/larp-loader/src/script_guard.rs` / `script_report.rs` / `crash.rs`):** Enabled by default (`LARP_SCRIPT_GUARD=0` disables), preventing fatal access violations at `+0x3de5030` (in-game console mission start) and `+0x4aad563` (entity search cleanup).
  - **Local shadow 8x8 dark-tile fix (`07c93bfb77fecebb.compute.hlsl` / `shadow_atlas.rs`):** Fixes cross-wave 8x8 tile reduction and missing barriers in local-light shadow compute shaders to eliminate flickering dark blocks.
  - **Doubled indirect mesh-shader conversion batches (`meshemu.rs`):** Increases `JOBS` from `256` to `512` per pass, halving `ClampAfter` barriers and compute root-signature switches on NVIDIA Pascal GPUs.
  - **11 GB VRAM shared-pool threshold (`cardmem.rs`):** Raises `SHARE_UNDER` from `10 GiB` to `11 GiB` so 11 GB cards (such as the GTX 1080 Ti with a `10.1 GB` DXGI budget) enable `share_pool()` and `tight_budget()`, preventing WDDM paging spikes during high-speed driving.
  - **`LARP_PINGPONG_EXCHANGE=0` by default (`lower.rs`, `PR #2835`):** Disables the LDS ping-pong exchange used when emulating Wave64 operations across Wave32 pairs in compute shaders, reducing compute latency on NVIDIA Pascal GPUs and ghosting trails in reflections.
  - **Priority boost for table rewriting (`thin.rs`, `PR #1896`):** Temporarily elevates writer threads to `ABOVE_NORMAL` when updating global descriptor tables, preventing background translation workers from blocking the main game thread (`LARP_THIN_PRIORITY=above_normal`).
  - **Fixed-size GPU commands `[u64; N]` (`thin.rs`, `PR #2737`):** Eliminates double writes into the command queue and lowers main-thread (`busiest thread`) CPU load during high-speed driving.
  - **Daytime phone emissive reduction (`phone_emissive.rs` + `LARP_EXP_AMBIENT_CLEAN=1`):** Sets the daylight phone-screen divisor to `0x2640_0000` (`/4096`, 50% lower daytime emissive luminance than `/2048`) and skips small secondary PIP viewports (`70x40`) in `ambient.rs` so the in-game phone screen remains crisp and readable in direct sunlight without bloom blowout or overexposing scene GI.

---

**D3D12-Pascal-Layer for NVIDIA GTX 10 (Pascal) cards.** An unofficial fork of D3D12-Pascal-Layer (git.D3D12-Pascal-Layer.build/skuza/D3D12-Pascal-Layer) that carries the GTX 10 support of pascal-gtx10: mesh-shader emulation on cards that have no mesh shaders, a live-tunable indirect-light stand-in, clean ray misses, frame generation on any card, and the pack's Pascal-specific fixes.

D3D12-Pascal-Layer (by **skuza**) is a high-performance standalone Windows x64 fork of `larp`, an Xbox Series compatibility layer. It runs the title from a copy you supply and focuses on pushing rendered frame rates, VRAM stability, and effortless PC setup. This fork keeps D3D12-Pascal-Layer's CPU-side work and adds what a GTX 10 card needs to render the title at all. It was built and measured on a **GTX 1080 Ti** paired with a **Ryzen 5 5600G**.

**This repository and its release ZIP contain no original game files, game code, game assets, saves, caches, or proprietary SDK binaries.** Supply your own copy of the Xbox Series title. The project is independent of the game's developer and publisher. The layer uses replacement HLSL written by hand or adapted from the layer's own shader translation output. See `shaders/replace/README.md` in the source tree.

All documentation in this repository is **English only**.

**Current release:** **v1.0-pascal-meshemu-layer** (base: D3D12-Pascal-Layer **v0.9.16** / upstream D3D12-Pascal-Layer **v0.7.5** with selective backports from **v0.8.1**, **v0.9.0**, and **v0.9.1**). See [CHANGELOG.md](CHANGELOG.md) for what was taken from upstream and what was kept.

## Upstream projects

- **D3D12-Pascal-Layer (Official Site & Downloads)** â€” D3D12-Pascal-Layer.build
- **D3D12-Pascal-Layer (Primary Git & v0.9.1 Release)** â€” git.D3D12-Pascal-Layer.build/skuza/D3D12-Pascal-Layer Â· v0.9.1 Release Notes
- **D3D12-Pascal-Layer (Mirror Repository)** â€” git.gtahub.st/skuza/D3D12-Pascal-Layer Â· v0.9.1 Mirror
- **D3D12-Pascal-Layer** â€” CheatoOfficial/D3D12-Pascal-Layer
- **pascal-gtx10** â€” cicicitroen/pascal-gtx10
- **larp** â€” larpcity/larp
- **Base and upstream tracking** â€” remotes, branches, merge steps, ported commits and evaluated fork candidates: [UPSTREAM.md](UPSTREAM.md)

## What this fork adds

- **Mesh-shader emulation (meshemu)**: the pack's mesh-shader conversion, corner batches (`JOBS=512`) and skip lists, so a Pascal card can run the title's mesh pipelines through the compute path. The bundled `d3d12.dll` proxy is built baseline SSE2 (no `/arch:AVX2`, no BMI2 `shlx`) since 0.9.9, and is preloaded before mods with a delay-load hook since 0.9.4/0.9.5.
- **Indirect-light stand-in**: a live-tunable ambient light pass (`ambient-live.txt`) that keeps interiors and overcast scenes lit when the card has no ray tracing. Offsets and smoothing are adjustable while the game runs. Since 0.9.10 the profile sets `scene=`, which bounds the fixed neutral fill and `night` floor by the scene's slow mean light so dark scenes stay dark instead of washing out under auto exposure (#113/#114); 0.9.12 makes the neutral fill actually reach the diffuse resolve and ships `scene=6`, while `LARP_EXP_AMBIENT_CLEAN=1` prevents small secondary viewports (phone camera/PIP) from overwriting main-camera GI cells.
- **Clean ray misses and Pascal lowering**: `LARP_RT_MISS` translation, barycentric and 16-bit lowering, `LARP_PINGPONG_EXCHANGE=0` Wave32 compute reduction, and the TEX LAYOUT hang skip for GTX 10 drivers.
- **Legacy AVX1 CPU support (Sandy Bridge / Ivy Bridge)**: since 0.9.8 the release ships `D3D12-Pascal-Layer-avx1.exe` (AVX1 + SSE4.2, no AVX2/FMA/BMI), the launcher picks it automatically on pre-Haswell CPUs, and `tools\ivb\` contains the static AOT title-image translator. Since 0.9.13 the legacy runtime is built for `target-cpu=sandybridge` and the translator lowers the title's F16C half-float conversions (`VCVTPH2PS` / `VCVTPS2PH`, all XMM/YMM register and memory forms, all rounding modes, NaN/Inf/denormal/overflow exact) to AVX1/SSE4.x, so **Sandy Bridge (i5-2500K/i7-2600K)** works; the same images also run on Ivy Bridge. See [docs/legacy-avx1-cpu.md](docs/legacy-avx1-cpu.md).
- **Lighting on cards without ray tracing**: a device below ray-tracing tier 1.1 makes every substituted ray-tracing site miss by itself, so the passes that write the lighting run instead of being refused (that refusal is what reads as black shadows and blinding emissives). `LARP_SOFT_RT=1` goes further: no site is substituted, each program keeps its BVH walk and the node test runs in software â€” real GI, reflections and ray-traced shadows, at shader-core cost.
- **Local-light shadows without ray tracing**: the five local-light shadow-ray programs have no translation, so on a card below tier 1.1 they used to be dropped, the shadow mask was never written, and everything near a street lamp, headlight or sign read as fully shadowed (black cars, windows and sky edges at night). Each now ships a *miss form* (`<hash>.compute.miss.dxil`, built with `-D LARP_RT_MISS`) that runs the pass with every shadow ray missing: lights reach the geometry they touch, without ray-traced occlusion. The log shows `with_miss_form=5` and no dropped draws.
- **Native rendering as a choice**: with the upscaler off, the render scale now takes effect (`LARP_RENDER_SCALE=1/1`, `2/3`, `0.5`; `1/1` renders the whole output, where the title's own upscaler always rendered two thirds), and FSR's native mode (`upscaler_mode=1.0`) renders at the output size instead of falling back to two thirds. Both measured on the GTX 1080 Ti at 1920x1080.
- **MVFG & XeSS frame generation on any card**: the layer's own multi-frame generator (`frame_generator = mvfg`, up to 4x) beside FSR, plus Intel XeSS 3.0.2 Frame Generation (`frame_generator = xess`, 2x with XeLL low-latency pacing) and `LARP_FG_TURN_RESET` (degrees) so a fast camera turn shows the real frame instead of a smeared generated one.
- **Pascal stability fixes**: the daytime phone-screen emissive fix (`0x2640_0000`), story mission script crash guards (`LARP_SCRIPT_GUARD`), the far-cascade shadow skip (`GTX10_OMBRES`), the `LARP_LEAVE_OUT` skip list merged into D3D12-Pascal-Layer's, and the Windows system D3D12 runtime selector (`LARP_AGILITY=0`) for cards that crash with the Agility SDK at world entry.
- **Benchmark mode**: `scripts/bench.ps1` measures a repeatable window from the layer's own per-frame log (`LARP_HITCH_MS=1` in a benchmarking profile): base fps, p50/p95/p99, 1% low, max, the frame-time split (prep, GPU wait), and the draw count so two runs can be checked for the same scene. `-Compare a,b` prints the delta and warns when the draw counts differ by more than 10%. It waits for the world before measuring and holds the camera still by alternating W and S.
- **Diagnostics**: `LARP_HITCH_MS` logs every real frame gap over the given milliseconds with where the time went (preparing, GPU wait, copyback, pipelines).
- **Quality-of-life**: an `exposure` setting (`LARP_EXPOSURE`, -2.0 to +2.0 EV), optional full pipeline retention at startup (`LARP_KEEP_GRAPHICS_PIPELINES`, `LARP_KEEP_WORLD_LOAD`), and `LARP_RESERVE_F5` so F5 stays with the Kerosene trainer (on-foot toggle moves to Shift+F6).

### Measured on a GTX 1080 Ti + Ryzen 5 5600G

| Test | Result |
|---|---|
| **v1.0-pascal-meshemu-layer (Custom Build)** Â· Open-world driving Â· XeSS Balanced + XeSS 3.0.2 FG 2x Â· Warm 25,758-shader cache | **24.2â€“25.8 base fps** (**49.0â€“51.7 presented fps** at 2x), **38.6 ms median frame time**, **0 hitches â‰¥100 ms** in steady driving, **~7,715 MB VRAM** (`2,237 MB` headroom) |
| D3D12-Pascal-Layer + Pascal port vs the LarpCity 1.3.1-rc.2 build, same spot, ~3,400 draws | **32.0 vs 26.9 fps (+19%)** |
| Live v0.9.10 Â· FSR 0.5 + XeSS 3.0.2 FG 2x Â· 30 fps cap | **30 base / p10 30 fps** (~60 shown at 2x), **0 stalls â‰¥150 ms**, resolve 0 failed, 2kâ€“3.9k draws/frame over repeated 10-minute ticks |
| Sustained idle in-world Â· 3x MVFG Â· render scale 0.9 | **30.7 real fps**, zero frame gaps â‰¥70 ms over 10 minutes; about 92 presented/s in the 3x run |

Conditions: tuned `settings.ini` (`Draw Scale 90%`, `Traffic/Crowd 35%`), full textures, shadows on, effects high, warm pipeline caches (`making=0`), RTSS/overlay hooks closed, and worker caps tuned for 6-core/12-thread CPUs (`LARP_PIPELINE_WORKERS=2`, `LARP_IN_WORLD_PIPELINE_WORKERS=1`, `LARP_THIN_PRIORITY=above_normal`, `LARP_STREAM_SPEED_RULE=soft`). Frame rate depends on the scene, the driver and the card.

## Requirements

- **An NVIDIA GTX 10 (Pascal) card** is the target. Tested here on a **GTX 1080 Ti (11 GB)**; the pack reports a GTX 1080, GTX 1070 Ti and GTX 1070 working, with 6 GB of VRAM or more. RTX cards also work and keep D3D12-Pascal-Layer's own DLSS/Streamline features. AMD and Intel cards are not supported: AMD cards often crash in the driver's shader compiler. On AMD, use LarpCity's AMD build.
- **Windows 10 1909 or newer** x64, and a Direct3D 12 GPU/driver with Shader Model 6.6, Resource Binding Tier 3 for direct descriptor indexing and 32-lane waves (hardware ray tracing requires DXR; GTX 10 uses the layer's miss/stand-in path). The package ships **Microsoft's Agility SDK 1.620.2** in `D3D12\` for the enhanced barriers (`D3D12_OPTIONS12`) and `ID3D12Device10` that older Windows needs; it is verified on a GTX 1080 Ti (device made, world entered, no removal). On Windows 11 24H2+ you can set `LARP_AGILITY=0` to use Windows' own runtime instead. Without either, the layer makes no device (`no D3D12 device; command lists will not run ... 0x887A0004`). Other GPUs, drivers and the Series X preset may behave differently. Direct3D 12 descriptor indexing requirements.
- **CPU:** the default `D3D12-Pascal-Layer.exe` needs an x86-64-v3 CPU with AVX2 (Haswell/Excavator/Zen or newer, tested on Ryzen 5 5600G 6C/12T). **CPUs without AVX2:** since 0.9.8 the zip also carries `D3D12-Pascal-Layer-avx1.exe`, built for Sandy Bridge-class CPUs (AVX1 + SSE4.2, no AVX2/FMA/BMI/F16C), plus the static title-image translator in `tools\ivb\`. The launcher picks `D3D12-Pascal-Layer-avx1.exe` automatically when the CPU lacks x86-64-v3; generate the translated images once from your own game copy with `tools\ivb\make-ivb-images.cmd "<game folder>" "<install>\cache\images"`. See [docs/legacy-avx1-cpu.md](docs/legacy-avx1-cpu.md).
- **Runtimes:** fetch FidelityFX FSR (and optionally XeSS 3.0.2, DLSS, Streamline, MFG-Unlocker, SDL3) with the launcher's **System â†’ Get Runtimes**, `Install.cmd`, or `scripts\get-runtimes.ps1`; every download is SHA-256 verified. FSR works on any card; XeSS 3.0.2 supplies both XeSS Super Resolution and XeSS Frame Generation (`libxess.dll`, `libxess_fg.dll`, `libxell.dll` in `xess\`).

The release already carries **`d3d12.dll`** beside `D3D12-Pascal-Layer.exe`, the mesh-shader proxy from the pascal-gtx10 pack (with its `meshemu\` folder: skip lists and the converter it runs). On a GTX 10 card it is required: it converts the title's mesh draws into vertex draws, and without it those draws are dropped. Since 0.9.4 the layer preloads this proxy by full path before mods or the title start; since 0.9.5 the MSVC delay-load notify hook (`__pfnDliNotifyHook2`) pins the delay-loaded `d3d12.dll` imports to that same handle, so a mod, overlay or plugin that loads System32's `d3d12.dll` (even one that loads both) cannot make the imports bind to the wrong module (`docs/mesh-proxy-preload.md`). Since 0.9.9 the shipped proxy is rebuilt without `/arch:AVX2` (baseline SSE2, no BMI2 `shlx`) so the legacy AVX1 runtime works on Ivy Bridge; see [CHANGELOG.md](CHANGELOG.md#099---legacy-cpu-fix-baseline-d3d12dll-mesh-proxy-no-bmi2-shlx).

**Do not copy files from the pascal-gtx10 pack over this folder.** That is a different build layout: it brings its own `larp.exe`, and pasting it in replaces the layer instead of patching it. This package is the patched layer already, with the proxy, its converter and the Agility runtime in the right places.

**Which D3D12 runtime runs is automatic.** With `D3D12\` present the layer asks for the Agility runtime (SDK 620), which is what makes Windows 10 work; the log then says `D3D12 runtime: asking Windows for SDK version 620`. Set `LARP_AGILITY=0` to use Windows' own runtime instead â€” that needs Windows 11 24H2+, and the log says `no D3D12\D3D12Core.dll beside larp.exe`.

## Quick start

Download `D3D12-Pascal-Layer-win64.zip` and `SHA256SUMS.txt` from the latest release (upstream base available at D3D12-Pascal-Layer.build), compare the hash (`Get-FileHash -Algorithm SHA256 .\D3D12-Pascal-Layer-win64.zip`), then extract the ZIP to a writable folder outside your game directory.

**One command does the rest.** Double-click **`Install.cmd`** and paste your game folder when asked, or run:

```powershell
.\Install.cmd "F:\Games\YourGameFolder"
```

It fetches the FSR runtime, checks the package, verifies the game folder, runs the preflight, and launches. Nothing is installed system-wide and no environment variables need setting. For XeSS upscaling or XeSS Frame Generation, install **Intel XeSS 3.0.2** from the launcher's **System â†’ Get Runtimes** (or `scripts\get-runtimes.ps1 -Components XeSS`).

### What it runs

| Script | What it does |
|---|---|
| `Install.cmd` | One-click wrapper for `scripts\install.ps1` |
| `scripts\install.ps1` | The whole sequence: package check â†’ FSR â†’ game folder â†’ preflight â†’ launch |
| `scripts\get-runtimes.ps1` | Downloads FidelityFX FSR and optional runtimes (`-Components XeSS,DLSS,Streamline,MFG,SDL3,...`), verified by SHA-256 |
| `scripts\import-game.ps1` | Checks the folder holds `game_scarlett_master.exe`, saves it to `game-path.txt` |
| `scripts\check-install.ps1` | Names anything missing and the command that fixes it |
| `Run-Pascal.cmd` | Starts the layer with the tuned Pascal & 6-core CPU profile (anti-RT guards, `LARP_EXP_AMBIENT_CLEAN=1`, worker limits `2/1`, `LARP_THIN_PRIORITY=above_normal`, `LARP_STREAM_SPEED_RULE=soft`, `ambient-live.txt` lighting profile) |
| `Run-Pascal-AVX1.cmd` | Same profile with `D3D12-Pascal-Layer-avx1.exe` for Sandy Bridge / Ivy Bridge CPUs without AVX2 |

### By hand, if you prefer

```powershell
.\scripts\get-runtimes.ps1 -Components FSR,XeSS
.\scripts\import-game.ps1 "F:\Games\YourGameFolder"
.\scripts\check-install.ps1
.\Run-Pascal.cmd
```

`import-game.ps1` remembers the folder, so `check-install.ps1` and `Run-Pascal.cmd` take no arguments afterwards.

### First launch & Cache Warning

Pipelines compile once (~25,758 shaders/pipelines). **Do not delete `cache\` or NVIDIA `DXCache` after precompilation**: clearing the cache forces ~40 concurrent background shader compiler workers (`making=40..41`) in-world, saturating 6-core CPUs at 80â€“90% and dropping base frame rates until prewarmed again. Always precompile offline first:

```powershell
.\D3D12-Pascal-Layer.exe prepare-shaders "F:\Games\YourGameFolder" --pipelines
```

Also keep **RivaTuner (`RTSS.exe`) / MSI Afterburner** closed (or exclude `D3D12-Pascal-Layer.exe` and `game_scarlett_master.exe`) when using XeSS Frame Generation, as `RTSSHooks64.dll` hooks into `libxess_fg.dll` and stalls `Present`. Always launch via **`Run-Pascal.cmd`** rather than `D3D12-Pascal-Layer-launcher.exe` so custom environment variables (`LARP_RT=off`, worker caps, and `LARP_EXP_AMBIENT_CLEAN=1`) are preserved.

### GUI launcher

Keep `D3D12-Pascal-Layer-launcher.exe` beside `D3D12-Pascal-Layer.exe` and open it to configure paths or download runtimes from **System â†’ Get Runtimes** (FidelityFX FSR, Intel XeSS 3.0.2, and on RTX cards NVIDIA Streamline plus built-in **MFG-Unlocker** for RTX 20/30/40 DLSS Frame Generation). Note that launching directly from `D3D12-Pascal-Layer-launcher.exe` writes `launcher-config.json` to `settings.ini`; for Pascal cards with custom `Run-Pascal.cmd` tuning, use the launcher for setup/runtimes and launch gameplay via **`Run-Pascal.cmd`**.

### Command line

Open PowerShell in the extracted folder. This example downloads the Direct3D runtime, DLSS, Streamline, MFG-Unlocker (for RTX 20/30/40 DLSS Frame Generation), FidelityFX, XeSS 3.0.2 and SDL3. Use `-Components D3D12` for the Direct3D runtime alone. The downloader verifies pinned SHA-256 digests and saves upstream license terms beside them.

```powershell
.\scripts\get-runtimes.ps1 -Components D3D12,DLSS,Streamline,MFG,FSR,XeSS,SDL3
$env:LARP_DLSS_PATH = Join-Path $PWD.Path 'dlss'
$env:LARP_STREAMLINE_DIR = Join-Path $PWD.Path 'streamline'
$env:LARP_MFG_UNLOCKER = Join-Path $PWD.Path 'mfg\MFGUnlocker.dll'
$env:LARP_FSR_PATH = Join-Path $PWD.Path 'fsr'
$env:LARP_XESS_PATH = Join-Path $PWD.Path 'xess'
$env:LARP_RESOLUTION = '1920x1080'
$env:LARP_FRAME_RATE = 'off'
.\D3D12-Pascal-Layer.exe run 'F:\Games\Xbox Series Title\game_scarlett_master.exe' --execute --console series-s
```

Run `.\D3D12-Pascal-Layer.exe config` to see the active data and cache paths. On Windows they default to `%LOCALAPPDATA%\larp\data` and `%LOCALAPPDATA%\larp\cache`. Set `LARP_DATA_DIR` and `LARP_CACHE_DIR` to store saves and precompiled shader caches on fast NVMe drives outside the source checkout.

### GTX 10 & 6-Core CPU Recommended Settings

On a Pascal card, pick a frame generator that works without Tensor Cores, and keep `frame_rate = off` and `reflex = off` when using **XeSS Frame Generation** (Intel XeLL handles pacing automatically):

```ini
# XeSS Super Resolution + XeSS Frame Generation (recommended on GTX 1080 Ti)
upscaler = xess
upscaler_mode = balanced
frame_generator = xess
frame_generation = 2x
frame_rate = off
reflex = off

# MVFG: the layer's own generator from motion vectors, any card, up to 4x
frame_generator = mvfg
frame_generation = 3x
frame_rate = 20      # pin the base so 3x/4x generated frames land evenly

# FSR Frame Generation: 2x on any card
frame_generator = fsr
frame_generation = 2x
```

Recommended `Run-Pascal.cmd` environment tuning for **GTX 1080 Ti (11 GB) + 6-core/12-thread CPUs (Ryzen 5 5600G)**:

```cmd
set "LARP_RT=off"
set "LARP_RT_WHOLE=0"
set "LARP_EXP_AMBIENT_CLEAN=1"
set "LARP_PIPELINE_WORKERS=2"
set "LARP_IN_WORLD_PIPELINE_WORKERS=1"
set "LARP_SUBRENDER_WORKERS=2"
set "LARP_HEAP_PASS_HELPERS=2"
set "LARP_THIN_PRIORITY=above_normal"
set "LARP_CARD_BUDGET=10240"
set "LARP_LAZY_PIPELINES=1"
set "LARP_DSTORAGE_BARRIER_PRIO=1"
set "LARP_DSTORAGE_SHIELD=1"
set "LARP_STREAM_SPEED_RULE=soft"
```

Do **not** select `upscaler = dlss` or `frame_generator = dlss` on a GTX 10 card â€” DLSS needs RTX Tensor Cores and NGX returns error 6. `Auto` falls back to FSR where DLSS is unavailable. External DLSS-to-FSR wrappers (OptiScaler `dxgi.dll`, `dlssg-to-fsr3`) are not supported and conflict with the layer's own hooks; use the built-in FSR/XeSS/MVFG paths above.

The GTX 10 lighting profile is the tested default on every launch path. `Run-Pascal.cmd` sets `LARP_AMBIENT=0.8`, `LARP_AMBIENT_ASIDE=1`, `LARP_AMBIENT_SPECULAR=0`, `LARP_EXP_AMBIENT_CLEAN=1`, and `LARP_AMBIENT_LIVE=<exe folder>\ambient-live.txt`. Together with the `0x2640_0000` phone-screen emissive divisor in `phone_emissive.rs`, this keeps interiors lit and prevents lamps, TVs, and the in-game phone screen from blowing out into glare/star flares in direct sunlight (#72, #73). In the in-game **F10** settings menu (Picture page), keep **Lighting preset** set to `file` to follow `ambient-live.txt` (`ambient=1.2`, `neutral=0`, `self=0.4`, `knee=2.0`, `night=0.15`, `preset_day=1.2,0.15`, `preset_night=0.8,0.01`, `scene=6`), or switch live between `day / indoor` and `night / contrast`.

### Native DLSS Frame Generation on RTX 20/30/40/50 (Built-in MFG-Unlocker)

On NVIDIA RTX GPUs (including RTX 20/30/40 series), the launcher integrates Universal MFG-Unlocker v1.7.3 directly alongside NVIDIA Streamline so you get **native DLSS Frame Generation (2Ã—â€“4Ã—) + NVIDIA Reflex** with much higher visual quality than FSR Frame Generation:

```ini
upscaler = dlss
upscaler_mode = quality
frame_generator = dlss
frame_generation = 2x
reflex = on
```

`upscaler_mode` takes `native` (DLAA: full resolution, Series X only), `ultra quality` (0.77), `quality` (2/3), `balanced` (0.58), `performance` (0.5), `0.45`, `0.4` or `ultra performance` (1/3).

### PC Setup

The launcher's **PC Setup** page (opened once on first start) checks the usual causes of crashes and low frame rates: pagefile, NVIDIA shader cache profile, which GPU runs `D3D12-Pascal-Layer.exe` on PCs with two GPUs, hardware-accelerated GPU scheduling, driver version, game files, controller remappers, overlays, RAM and disk space, plus settings for your card's VRAM.

### Mods (ViceHook & VISE Coexistence)

`.dll` and `.asi` mods in a `mods` folder beside `D3D12-Pascal-Layer.exe` load before the game starts (ported from LarpCity). `.asi` files beside ViceHook (`vicehook.dll`) are left to it. `LARP_MODS_DIR` adds another folder, `LARP_NO_MODS=1` turns loading off. Mods run with full access to your PC: only use ones you trust.

- **ViceHook mods (`mods\`):** Native DLL/Luau mods (such as *Homestead*, *Motels*, *Living Memory*, and fishing scripts) run inside `mods\` via `ViceHook.dll`.
- **VISE script mods (root folder beside `D3D12-Pascal-Layer.exe`):** Mods using the VISE extender (`xinput1_4.dll`, `vise_core.dll`, `plugins\`, `scripts\`, such as *The Contractor*) run cleanly alongside `mods\` from the root directory without conflicting with ViceHook. Do not place VISE files inside `mods\`, and keep loose `.luau` files in `scripts\` at or below 8.
- **Multiplayer (FasterMP, formerly SixM):** traidy2222/FasterMP works with this native DLL loader (`sixm.dll` + `sixm_host.dll` in `mods\`; set `LARP_RESERVE_F8=1` and `LARP_RESERVE_F9=1`). See [docs/mods-and-multiplayer.md](docs/mods-and-multiplayer.md).

### Ultrawide (built-in VI-Ultrawide)

Turn on **Ultrawide** in the launcher's Graphics page (or set `LARP_ULTRAWIDE=1`) to play at your monitor's own resolution: 21:9, 32:9 or any other shape, with the HUD and menus laid out for it and the loading art fitted. It is VI-Ultrawide by **outcome**, built into `D3D12-Pascal-Layer.exe` (no `dxgi.dll` needed). Its options are in `ultrawide\uw-options.ini` beside `D3D12-Pascal-Layer.exe`.

**16:10 monitors:** pick a 16:10 size in the launcher's Resolution list (3840x2400, 2560x1600, 1920x1200, 1680x1050 or 1280x800), or set `LARP_RESOLUTION` to one.

### Native PC Keyboard & Mouse Controls

D3D12-Pascal-Layer ships with native 1:1 raw mouse aiming, context-aware per-seat driving/boat/aircraft controls, surgical native RAGE actions (`H` headlights, `G` quick throw/detonate, `X` swap camera shoulder, `Ctrl` underwater dive, `RMB` drive-by aim without braking, scroll-wheel weapon switching, 0 ms minigame right-stick detection), PC keyboard key-cap / PlayStation button prompts, and a live in-game **`F10 â†’ Controls`** editor (ported from `CNF-Mouse-Keyboard`, `Night6767/NativeKeyboardandMouse`, `Darner`, and `larpcity/larp`, GPL-3.0-or-later).

> **In-game preset:** Set the title's in-game controller scheme (**Pause â†’ Settings â†’ Controls**) to **`Classic`** (the game's stock default on fresh saves) so `Shift` = Sprint, `Ctrl` = Crouch, `Space` = Jump/Handbrake, `R` = Reload, `Q` = Cover, and PC key-cap prompts match out of the box.

- **Live hotkeys:** `F5` Force On-Foot toggle (moves to `Shift+F6` when `LARP_RESERVE_F5=1`) Â· `F6` cursor lock/unlock Â· `F7` First-Person View Â· `F8` cycle vehicle camera auto-center (`auto` 1.5 s / `off` / `on`) Â· `[` / `]` live AimSensitivity Â· `F9` performance HUD Â· `F10` settings & live Controls Â· `Alt+Enter` borderless fullscreen toggle.

### Post-Processing & Screen Effects

In **Settings â†’ Graphics â†’ Post-Processing & Screen Effects** (also in `settings.ini` and the in-game `F10` menu), you can toggle:

- **Motion Blur** (`motion_blur`) â€” camera and object motion blur.
- **Depth of Field** (`depth_of_field` / `LARP_DEPTH_OF_FIELD=0`) â€” *experimental*; disables depth-of-field blur so everything stays in focus.
- **Vignette** (`vignette` / `LARP_VIGNETTE=0`) â€” *experimental*; disables final-pass corner darkening.
- **Aim & Speed Vignette** (`aim_vignette` / `LARP_AIM_VIGNETTE=0`) â€” *experimental, build 1.0.2.1*; disables the extra dark vignette and exposure shift while aiming or driving fast.
- **Dark Screen Edges** (`dark_edges` / `LARP_DARK_EDGES=0`) â€” *experimental, partial*; disables the dark top/bottom/side screen gradients.
- **Heat Haze** (`heat_haze` / `LARP_HEAT_HAZE=0`) â€” *experimental*; removes heat shimmer distortion while keeping sky and atmospheric scattering intact.

## Performance

The figures in this section are upstream **D3D12-Pascal-Layer's** benchmarks on an **RTX 3070**, kept for reference. The GTX 1080 Ti numbers are in [Measured on a GTX 1080 Ti + Ryzen 5 5600G](#measured-on-a-gtx-1080-ti--ryzen-5-5600g).

Measured on an **RTX 3070 8 GB** + **Ryzen 5 7600 (6C/12T)**, Xbox Series S preset, **1920Ã—1080**, **DLSS Quality (Preset K)**, **Hardware Ray Tracing ON**, **Native / Frame Generation OFF**, 8 subrender workers, warm caches:

### D3D12-Pascal-Layer v0.4.0 vs LarpCity `v1.2.6-rc.2` (Back-to-Back Warm Runs, `-NoCardTimes`)

| Benchmark | **D3D12-Pascal-Layer v0.4.0** | LarpCity `v1.2.6-rc.2` (`06c7b857`) | Gain |
| --- | ---: | ---: | ---: |
| **City â€” Median (120 s open world)** | **`30.4 fps`** (`33.0 ms`) | `25.4 fps` (`39.4 ms`) | **+19.7%** (`+5.0 fps` / `-6.4 ms`) |
| **City â€” Matched Draws (`8.4kâ€“9.1k`)** | **`29.8 fps`** | `26.0 fps` | **+14.6%** (`+3.8 fps`) |
| **City â€” 1% Low (p99 frametime)** | **`23.4 fps`** (`42.8 ms`) | `20.4 fps` (`49.1 ms`) | **+14.7%** (`+3.0 fps`) |
| **City â€” CPU Frame Prep** | **`3.9 ms`** | `6.3 ms` | **-38.1%** (`-2.4 ms`) |
| **Prologue â€” Median (best of 2 `rc.2`)** | **`47.0 fps`** | `43.2 fps` | **+8.8%** (`+3.8 fps`) |
| **Prologue â€” 1% Low (p99 frametime)** | **`36.2 fps`** | `33.0 fps` | **+9.7%** (`+3.2 fps`) |
| **Prologue â€” Peak VRAM** | **`6,122 MB`** | `6,414 MB` | **-292 MB** |

### Offline shader prewarming

To pre-translate shaders into the active `LARP_CACHE_DIR\shaders` cache before launching (also integrated into the GUI launcher):

```powershell
.\D3D12-Pascal-Layer.exe prepare-shaders 'F:\Games\Xbox Series Title' --pipelines
```

## Diagnosing long frames

Keep the shader cache when updating. The first launch can take longer while D3D12-Pascal-Layer refreshes the pipeline manifest. It loads previously used pipelines and shadow casters while there is enough free RAM and Windows commit space.

The log reports frame intervals of 65 ms or more after startup. Search for `hitch: frame interval` and `DLSS frame generation: paused`. Times are in milliseconds.

| Variable | Effect |
| --- | --- |
| `LARP_HITCH_MS=100` | Log frames of 100 ms or longer. Set to `0` to disable these reports. |
| `LARP_THIN_PRIORITY=above_normal` | Boost descriptor/command translation worker priority to prevent main-thread stalls (`normal` restores default). |
| `LARP_PIPELINE_WORKERS=2` | Cap startup pipeline translation threads (recommended `2` on 6-core CPUs). |
| `LARP_IN_WORLD_PIPELINE_WORKERS=1` | Limit pipeline workers after startup to one so in-world compilation never starves gameplay threads. |
| `LARP_STREAM_SPEED_RULE=soft` | Throttle rising texture band requests gracefully under memory/queue pressure while driving (`off` or `title` restores stock behavior). |
| `LARP_SCRIPT_GUARD=0` | Disable story mission script crash guards (`+0x3de5030` and `+0x4aad563`). Enabled (`1`) by default. |
| `LARP_EXP_AMBIENT_CLEAN=1` | Skip small secondary/PIP viewports in the ambient stand-in pass so phone renders do not pollute main-camera GI. |
| `LARP_LAZY_PIPELINES=1` | Skip replay of the full pipeline list at startup. |

Scheduling, pipeline retention and long-frame diagnostics incorporate work from recompdev/Tequila v0.1.0 under the GNU GPL.

## Build from source

Install Rust via rustup, Visual Studio Build Tools with the C++ x64 workload and Windows SDK, and an x64 DirectX Shader Compiler. This checkout specifies its Rust toolchain in `rust-toolchain.toml`.

To build the runtime binary directly:

```powershell
cargo build --release --bin D3D12-Pascal-Layer
```

To package a clean checkout, run the release script (`-AllowDirty` for local uncommitted edits):

```powershell
.\scripts\build-release.ps1 -AllowDirty
```

## License and credits

D3D12-Pascal-Layer is licensed under **GPL-3.0-or-later**. Third-party source retains its upstream notices. Publish each binary release alongside equivalent access to the complete corresponding source for that exact build at no additional charge, including its build scripts, shader sources, and launcher sources when applicable. See [LICENSE](LICENSE) and GPLv3 section 6. The full credit chain is also in [CREDITS.md](CREDITS.md).

- **D3D12-Pascal-Layer (Official)** â€” by skuza and contributors: D3D12-Pascal-Layer.build Â· git.D3D12-Pascal-Layer.build/skuza/D3D12-Pascal-Layer Â· git.gtahub.st/skuza/D3D12-Pascal-Layer.
- **D3D12-Pascal-Layer** â€” maintained by CheatoOfficial and contributors: CheatoOfficial/D3D12-Pascal-Layer.
- **pascal-gtx10** â€” by cicicitroen and contributors: cicicitroen/pascal-gtx10.

