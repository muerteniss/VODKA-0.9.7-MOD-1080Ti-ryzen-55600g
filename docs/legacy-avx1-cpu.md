# Legacy CPUs without AVX2 (AVX1 / Sandy Bridge & Ivy Bridge build)

Since 0.9.8 PascalVODKA ships two runtimes in `vodka-win64.zip`:

- `vodka.exe` - the normal x86-64-v3 build (AVX2/FMA/BMI), for Haswell and newer CPUs.
- `vodka-avx1.exe` - a legacy build compiled for `target-cpu=sandybridge` since 0.9.13 (AVX1 + SSE4.2 + PCLMULQDQ + AES, no AVX2/FMA/BMI/F16C/RDRAND). It has no `VODKA-CPU:x86-64-v3;` marker, so it starts on pre-Haswell CPUs.

The title's own code (Xbox Series build 1.0.2.1) also contains AVX2/FMA/BMI/LZCNT/MOVBE and F16C instructions, so rebuilding only the runtime is not enough. `tools\ivb\` contains the static AOT translator: it rewrites the title images from your own game copy into AVX1 + SSE4.2 code, without F16C, and loads them in place of the stock prepared images.

## Requirements

- CPU: Intel Sandy Bridge or newer without AVX2 (e.g. i5-2500K, i7-2600K, i7-3770K, Xeon E5-2696 v2, or any AVX2 CPU - the legacy build also runs on newer CPUs). Sandy Bridge is supported since 0.9.13 because F16C half-float conversions are lowered.
- Windows 10/11 x64, Python 3.12 on the machine that generates the images (any PC with the game files works; the images can be copied to the legacy PC).
- A GTX 10 (Pascal) GPU and the bundled baseline `d3d12.dll` proxy as for the normal build.

## Generate the translated title images (once per game build)

In a terminal opened in the extracted `vodka-win64` folder:

```bat
tools\ivb\make-ivb-images.cmd "C:\path\to\game folder" "C:\path\to\vodka-win64\cache\images"
```

The wrapper installs the Python requirements (`iced_x86==1.21.0`, `blake3==1.0.12`) for Python 3.12 if they are missing (`py -3.12 -m pip install --user -r tools\ivb\requirements.txt`) and runs `tools\ivb\aot_patch_pe.py`. It reads only the six title PE files from your game folder and writes:

- `victory-ivb-b99f876b74d4a77f.dll` (game executable, with the ~18 MiB `.ivb` trampoline section)
- `victory-ivb-2d3fbea0ca5034e7.dll`, `victory-ivb-cb71456919aada87.dll`, `victory-ivb-45d7eba75627fecc.dll`, `victory-ivb-f2a1938cf34f2ba6.dll`
- `victory-ivb-f44b2f3a6ef11c20.dll` if `amd_fidelityfx_upscaler_xbox.dll` is present

No game files or translated images are shipped in the release; the images are derived from your own copy and are written where you point `--out-dir`.

The loader looks for `victory-ivb-<hash16>.dll` in `cache\images` (the cache directory's `images` folder), next to it, or in the folder named by `LARP_IVB_DIR`. Set `LARP_NO_IVB=1` to force the stock prepared image instead (only useful on AVX2 CPUs).

## Launch

- **Launcher:** Play as usual. `vodka-launcher.exe` checks the CPU baseline marker; on a CPU lacking x86-64-v3 features it automatically launches the sibling `vodka-avx1.exe` from the same folder. If `vodka-avx1.exe` is missing it shows the missing features and points to this document.
- **Run-Pascal.cmd:** use `Run-Pascal-AVX1.cmd` (sets `VODKA_EXE=vodka-avx1.exe` and calls `Run-Pascal.cmd`), or set `VODKA_EXE` yourself.
- Keep `vodka.exe` and `vodka-avx1.exe` in the same folder. The first launch on the legacy build habitually rebuilds its pipeline cache once; later launches are quick. Do not delete `cache\`.

## How it works

- The mesh proxy `d3d12.dll` is built from meshemu's `proxy` with `/arch:SSE2` (no `/arch:AVX2`), so it has no BMI2/AVX2 code in the proxy itself; `tools\ivb\scan_legacy_pe.py` audits a PE for BMI2 (`shlx`/`shrx`/`bzhi`/`pdep`/`pext`) and non-Sandy CPU features.
- `tools\ivb\aot_patch_pe.py` decodes every `.pdata` function and leaf gap (CFG + jump tables) of the six images, lowers unsupported instructions with `tools\ivb\ivb_lower.py` (226 instruction forms), rewrites short sites in place and puts longer sequences in the `.ivb` trampoline section, then verifies the result loads with `LoadLibraryExW`.
- **F16C lowering (0.9.13):** the title has 3,303 `VCVTPS2PH`/`VCVTPH2PS` sites in the game executable and 26 in `XboxBvhBuilder.dll`, covering 128-bit and 256-bit register/memory forms and rounding modes 0-3. `ivb_lower.py` lowers them to AVX1/SSE4.x integer/float vector sequences with 4 saved YMM temporaries from the TEB scratch block, no stack use. Results were checked bit-for-bit against the host's native F16C for every 16-bit half value (exhaustive `VCVTPH2PS`) and randomized/edge `VCVTPS2PH` inputs in all four rounding modes, including either source/destination alias, memory operands and preservation of source registers.
- The lowerer uses 128 bytes of per-thread scratch in TEB `gs:[0x1580..0x1600]` (TLS slots 32..47). `larp_loader::reserve_ivb_tls_scratch()` reserves those slots first thing in `main()`; `larp_loader::load()` loads the translated image instead of writing/loading the stock prepared image.
- Translator source: the AVX1 prototype shared in [skuza-oss/vodka#815](https://github.com/skuza-oss/vodka/issues/815) by `qwowoodkdjdjrrbfj` (GPL-3.0-or-later), adapted for PascalVODKA: no `victory.exe` dependency (BLAKE3 computed in Python), Python preparation matching the loader, Ultra GI repair, CLI/wrapper, and the 0.9.13 F16C lowering.

## Validation in this fork

- Generated all six images from game build 1.0.2.1 (Xbox Series 1.0.2.1-CYBERLEEK) with the Python fallback: 386,540 sites rewritten in the game executable (about 319k out-of-line trampolines, 71,125 in-place) plus the smaller DLLs (`aot_patch_pe.py` reports `LoadLibraryExW=OK` for every image). The 0.9.13 regenerated game image has a 17.04 MiB `.ivb` section and reloads cleanly.
- **0.9.13 F16C lowering:** a ray/bit-exactness harness ran every lowering form against native F16C on the AVX2 development host; the generated images were scanned: no `VCVTPH2PS`/`VCVTPS2PH` instructions remain in `.text` or `.ivb`, and no unsupported CPU features appear in the translated code. The legacy runtime built with `-C target-cpu=sandybridge` contains no F16C, RDRAND or AVX2/BMI instructions (instruction audit).
- **Live run:** the freshly generated images are loaded through the patched loader in the live GTX 1080 Ti run (log: `loading AOT Ivy Bridge translated module` for all five used images), which reaches the main menu and enters the world; the 24/7 watchdog tick measures base 30 / p10 30 x2 (~60 shown), 0 stalls >=150 ms, resolve ran/0 failed. This validates the F16C-lowered images on real title code; it runs on the AVX2 host, so a real Sandy Bridge hardware report (i5-2500K / i7-2600K) is still requested.
- Earlier 0.9.8/0.9.9 validation: translated images and legacy runtime loaded in a live GTX 1080 Ti run on an AVX2 host, then on a real Ivy Bridge-EP Xeon E5-2690 v2 + GTX 1080 Ti (10 cores, QEMU/KVM, 0.9.8 build) the legacy runtime + AOT images reached the menu and world after the 0.9.9 fix that removed BMI2 `shlx` from the baseline `d3d12.dll` mesh proxy.
- Dependency audit for the legacy build: the runtime and bundled C code compile for SSE2/AVX1 without AVX2/FMA/BMI/F16C; translated images have zero unhandled sites. The stock `victory-*` images are not used when translated images are present.
