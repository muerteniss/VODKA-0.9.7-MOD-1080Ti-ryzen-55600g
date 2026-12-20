# Compatibility queue

GitHub issues are the live queue; this file is the map. It says which track a report belongs to, what a port
is waiting for, and what a tester can do next. Read [AGENTS.md](AGENTS.md) for the evidence a report needs.

**Status (2026-12-20, PascalVODKA 0.9.12):** 0 open issues and 0 open PRs on GitHub. Closed reports stay
reopenable with logs; the tracks below are the standing queues.

## Tracks

| Track | Issue | Starting point | What counts as verified |
|---|---|---|---|
| **HDD / slow storage** | [#8](https://github.com/CheatoOfficial/pascalvodka/issues/8) | 0.9.11 adds DStorage zlib retries with uncached direct I/O and reads plain files directly into held mip buffers; unit tests pass. | A cold run from a mechanical drive, with and without an SSD cache. |
| **Older CPUs (no AVX2)** | [#9](https://github.com/CheatoOfficial/pascalvodka/issues/9), [#108](https://github.com/CheatoOfficial/pascalvodka/issues/108) | Shipped in 0.9.8 (`vodka-avx1.exe` + `tools\ivb\` AOT translator) and fixed in 0.9.9 (baseline SSE2 `d3d12.dll`, no BMI2). Validated on a real Ivy Bridge-EP Xeon E5-2690 v2 + GTX 1080 Ti (~22 fps native mean). | A second Ivy Bridge or pre-Haswell AMD run, and F16C lowering for Sandy Bridge (i5-2500K/i7-2600K). See [docs/legacy-avx1-cpu.md](docs/legacy-avx1-cpu.md). |
| **AMD Polaris** | [#6](https://github.com/CheatoOfficial/pascalvodka/issues/6) | Not supported by this fork; upstream VODKA's Radeon work is experimental and AMD cards often crash in the shader compiler. Use [LarpCity's builds](https://github.com/larpcity/larp/releases). | A clean boot, world entry and lighting report on an RX 470/480/570/580/590 if support is attempted. |
| **Intel Arc / iGPU** | [#10](https://github.com/CheatoOfficial/pascalvodka/issues/10) | Nothing yet; needs a first log through device creation, shader preparation and world entry with the adapter named. | A log through device creation and world entry on Arc or an iGPU. |
| **Lighting / visual** | [#5](https://github.com/CheatoOfficial/pascalvodka/issues/5), [#7](https://github.com/CheatoOfficial/pascalvodka/issues/7), [#113](https://github.com/CheatoOfficial/pascalvodka/issues/113), [#120](https://github.com/CheatoOfficial/pascalvodka/issues/120) | 0.9.10 introduced scene-relative light bounds and F10 Lighting presets; 0.9.12 makes the neutral fill actually apply to the diffuse resolve and ships `scene=6` (`min(2, 6 × scene mean)`), removing the estimator's colored night residue/grain while matching the old `ambient=6` level. | Same-scene before/after frames at night and day on other GTX 10 systems; `neutral fill bounded by the scene's light recorded` in the log. |
| **Mesh shaders** | [#4](https://github.com/CheatoOfficial/pascalvodka/issues/4), [#76](https://github.com/CheatoOfficial/pascalvodka/issues/76), [#79](https://github.com/CheatoOfficial/pascalvodka/issues/79) | 0.9.4 preloads the proxy before mods; 0.9.5 pins delay-loaded `d3d12.dll` imports to it; 0.9.9 ships the baseline SSE2 proxy. | The jail-door checkpoint with no freeze on first visit, with `mods\` present. |
| **Frame generation** | [#114](https://github.com/CheatoOfficial/pascalvodka/pull/114), [#115](https://github.com/CheatoOfficial/pascalvodka/issues/115) | Built-in FSR/XeSS 3.0.2/MVFG frame generation; 0.9.11 adds XeSS status-failure clearing and streamed-texture repairs. External OptiScaler `dxgi.dll` / `dlssg-to-fsr3` injection is not supported. | Stable 2x XeSS FG or 3x–4x MVFG with a pinned base rate and no frame gaps ≥150 ms. |
| **Startup crash** | [#2](https://github.com/CheatoOfficial/pascalvodka/issues/2) | The release bundles the Agility runtime in `D3D12\` (SDK 1.620.2); `LARP_AGILITY=0` selects the system runtime on Windows 11 24H2+. | A log from a machine where the default Agility path fails. |

## Ports in 0.9.11

Upstream `skuza-oss/vodka` commits cherry-picked from `v0.7.6`–`v0.8.1` ahead of the full rebase (unit tests
pass; live validation on the GTX 1080 Ti is the release check). Details and credits are in [UPSTREAM.md](UPSTREAM.md#ported-upstream-commits).

| Port | Upstream | Area |
|---|---|---|
| Indirect clamp barrier flush | `0ed001f0` | correctness |
| XeSS FG observed status clear on query failure | `6c9ab454` | frame generation |
| Comparison sampler mip-bias detection | `e4cf5402` (#4160) | visual correctness |
| Incomplete streamed-texture repair | `65c272da` (#4020) | texture correctness |
| DStorage zlib retry without Windows file cache | `8824de09` | streaming |
| Mip zero detile once per slice | `3377e4e9` | streaming/CPU |
| Plain-file reads into held mip buffers | `7971c019` | streaming/CPU |
| `tablefill` inline fast paths | `aba9afc4` | CPU preparation |
| Shadow refresh scratch reuse / non-SipHash ranges | `b8671759` (#4270) | CPU preparation |
| Bundle refill unused descriptor ranges | `8f400a64` (#4007) | descriptor stability |

## Triaged, not taken yet

| Item | Why not / what it needs |
|---|---|
| Upstream v0.8.x rebase (#110) | 229 commits ahead of base v0.7.5; submission/descriptor CPU hot paths, pager overlap fix (`c21b51c3`), VRAM directslab and 8 GB tuning, frame-generation readiness UI, launcher v5. Large conflict surface with the Pascal port; needs its own branch and full live validation. |
| Trail / scattering dispatch split (`9eaebdc8`, #4224) | Tested and reverted: at ~5.1–5.3k draws it measured 28.1–28.5 vs 29.5–30.0 base fps on 0.9.10, adding ~2 ms/frame and losing the 60-shown floor. Revisit as opt-in or with the rebase. |
| Launcher DLL hardening (`1b586687`, `b6eba2c4`, `94ca6b8c`) | Ignore game mod DLLs beside the launcher / process-local search restriction; our launcher predates the `platform/windows` module, port with the `windows` crate. |
| Clancy fork 8 GB card memory (`ka1qux/clancy-larp` v1.11.0) | Alias-pool sharing by budget, small card heaps under 10 GB, geometry chunks, residency refusal, faster compute structurisation; file names and base differ, needs a dedicated port after the rebase. |
| Sandy Bridge F16C lowering | `VCVTPH2PS`/`VCVTPS2PH` lowering to AVX1/SSE2 is not in our translator or in Elzu/allydevs0's; needed for i5-2500K/i7-2600K. |
| `cgz12345/larp-nomesh-patch` v0.8.9 | Legacy-GPU fork distributed as patch sets; Dec 15–19 commits are docs/release notes. |
| `acidzloco/gtx-pascal-release` v4.1 | BC1/BC3 compress shader replacements and presets; evaluate shaders separately before merging. |
| `gleb4456/LARP-no-rtx-fix` | Its soft-RT path is already in this fork as `LARP_SOFT_RT=1`. |

## Waiting on hardware

| Item | Needs |
|---|---|
| Sandy Bridge build | F16C lowering, then a tester with an i5-2500K/i7-2600K |
| Another non-AVX2 CPU | A second Ivy Bridge / pre-Haswell AMD run of 0.9.9+ |
| 6–8 GB GTX 10 cards | Reports from GTX 1060 6 GB / GTX 1070 / GTX 1080 owners on 0.9.10+ with tuned settings |
| Intel adapter | Any Arc or iGPU log through device creation and world entry |
| HDD streaming | A cold run from a mechanical drive, with and without an SSD cache |

## After 0.9.10

- **Lighting default changed.** `ambient-live.txt` and `ambient-live-defaut.txt` ship `scene=6` (0.9.12) with the neutral fill active; `neutral=0` returns to the `ambient=6` estimate (raise) path, and `LARP_AMBIENT_SCENE=0`/`scene=0` restores the old fixed neutral fill and night floor.
- **Shader preparation is slower once after a translator change.** The first launch re-translates pipelines; keep `cache\` between launches. Upstream v0.8.x rebase will trigger this again.
- **Legacy CPU path needs translated images.** Generate them once per game build with `tools\ivb\make-ivb-images.cmd`; the stock prepared images do not start on pre-Haswell CPUs.
- **Upstream stays at v0.7.5 until the rebase.** Selected v0.7.6–v0.8.1 fixes are cherry-picked as listed above; see [UPSTREAM.md](UPSTREAM.md).
