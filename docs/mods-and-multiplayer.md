# Mods, quality-of-life/performance mods, and multiplayer

PascalVODKA keeps VODKA's native mod loader and adds the Pascal fixes below. This page covers the
loader rules, the built-in quality-of-life/performance features, and the community multiplayer mod
formerly called **SixM**, now **FasterMP**.

## How the mod loader works

- `.dll` and `.asi` files in the `mods` folder **beside `vodka.exe`** load before the title starts.
  `LARP_MODS_DIR` adds another folder, searched first; `LARP_NO_MODS=1` disables mod loading.
- Files are loaded in file-name order within a folder. The first copy of a file name wins, so keep
  only one copy of a mod across `LARP_MODS_DIR` and `mods\`.
- `.asi` files beside ViceHook (`vicehook.dll`) are left to ViceHook; it loads them itself.
- Mods run inside the game process with full access to your PC. Only install mods from sources you
  trust, and do not put ZIPs or nested mod folders in `mods\`.
- The loader is ported from LarpCity; the mesh-shader `d3d12.dll` proxy is preloaded before mods
  so a mod cannot replace the GPU proxy's binding candidate (`docs/mesh-proxy-preload.md`).

## Built-in QoL and performance features

You do not need a mod for these; they ship in `vodka.exe`:

- **Performance:** Pascal lowering (mesh-shader emulation via `d3d12.dll`), ray-miss/stand-in
  lighting, indirect-light ambient stand-in (`ambient-live.txt`), FSR/XeSS frame generation,
  MVFG frame generation, `LARP_DRAW_SCALE`, crowd/traffic density, optional `LARP_AGILITY=0`, and
  pipeline/world-load retention controlled by the launcher/profile.
- **Controls and QoL:** native raw mouse aiming, context-aware driving/boat/aircraft controls,
  native RAGE actions (headlights, quick throw, shoulder swap, dive, drive-by aim, wheel switching),
  PC key-cap/PlayStation prompts, in-game **F10** controls/settings editor, `F6` cursor lock,
  `F7` first-person view, `F8` vehicle camera auto-center, `F9` performance overlay, `[`/`]`
  aim sensitivity, and `Alt+Enter` borderless toggle.
- **Ultrawide:** VI-Ultrawide is built into `vodka.exe` (launcher's **Ultrawide** toggle or
  `LARP_ULTRAWIDE=1`) with `ultrawide\uw-options.ini`; no separate `dxgi.dll` wrapper is needed.
- **Trainer coexistence:** `Run-Tuned.cmd` sets `LARP_RESERVE_F5=1` so **F5** stays with the
  Kerosene trainer (`Shift+F6` then toggles on-foot mode).
- **Do not stack older wrappers:** OptiScaler/dxss wrappers and old `dxgi.dll` mods are not
  supported (issues #115 and #117); use the launcher's native FSR/XeSS/MVFG options instead.

## Multiplayer: FasterMP (formerly SixM)

[FasterMP](https://github.com/traidy2222/FasterMP) (GPL-3.0-or-later) is a community multiplayer
mod for larp-derived runners. It adds a server browser, chat and Luau resources, and works through
a native DLL mod loader. It is not bundled with PascalVODKA and is not affiliated with Rockstar,
Take-Two or FiveM. Use its official releases; protocol `p11` is current at the time of writing,
and the client/server protocol must match.

### Install

**Automatic (recommended):** download `SixM-Windows-Launcher.zip` from
[FasterMP Releases](https://github.com/traidy2222/FasterMP/releases/latest), extract it, then use
`launcher.bat` / `sixm-launcher.exe` and choose your PascalVODKA runner (`vodka.exe`). **INSTALL
ONLY** puts the files in place; **PLAY** launches through it.

**Manual:** download `sixm-mod-p11.zip` (or the current `sixm-mod-*.zip`) from the same releases
page and copy **both** `sixm.dll` and `sixm_host.dll` into `mods\` beside `vodka.exe` (or into the
folder named by `LARP_MODS_DIR`, searched first). Close the game first. Keep one copy of each file;
do not copy nested folders.

If you launch through `vodka-launcher.exe`, FasterMP recognises the VODKA runner from its saved
settings when the paths match. When you start `vodka.exe` directly or through a custom batch file,
set `LARP_NO_MODS=0` (or remove any disabling value) so the mods folder is read.

### Hotkeys and conflicts

FasterMP opens its server browser with **F8** and its console with **F9** (browser/console keys are
configurable in the mod; `Ctrl+Shift+F8` opens its recovery console). PascalVODKA uses F8 for
vehicle camera auto-center, F9 for its performance overlay, and F7 for first-person view. Earlier
builds swallowed F9 from the title's input, so FasterMP could not see it.

Since 0.9.13 the built-in F7/F8/F9 hotkeys can be reserved for mods with environment variables:

```bat
set LARP_RESERVE_F7=1
set LARP_RESERVE_F8=1
set LARP_RESERVE_F9=1
```

Reserved keys are not handled by the runtime and are passed through to the title and mod hooks.
For FasterMP set `LARP_RESERVE_F8=1` and `LARP_RESERVE_F9=1` (add `LARP_RESERVE_F7=1` only if you
rebind FasterMP to F7). Put those lines in your launcher batch file before it starts `vodka.exe`,
or set them as user environment variables. `LARP_RESERVE_F5=1` is the existing equivalent for the
Kerosene trainer.

### Check and troubleshoot

- In game, `F8` opens the server browser; `F9` opens the console (`Ctrl+Shift+F8` recovery console).
  Pick a server with the same protocol/build; Free Roam or Story Mode is confirmed by the game.
- For manual installs check `sixm-host.log` beside the host DLL; with the launcher check
  `%LOCALAPPDATA%\larp\logs\sixm-host.log` (or the path printed by the launcher). Look for
  `host: installed` or `existing mod API v4 runner`; startup success alone does not prove in-game
  calls work.
- Make sure only one copy of `sixm.dll`/`sixm_host.dll` is loaded: the first mods folder searched wins.
- If a previous `dxgi.dll` wrapper or unsupported upscaler wrapper is present, remove it first
  (#115/#117).
- The launcher may detect a runner named `larp.exe` differently from `vodka.exe` (FasterMP keys
  runner detection on file name and embedded variables). Use the shipped `vodka.exe` name when
  installing through the FasterMP launcher.
- Report multiplayer issues with the FasterMP build, protocol, server type, runner build hash
  (`VODKA-BUILD-ID` in the log), `sixm-host.log`, and whether the game reached the world.
  Compatibility with this fork's mod loader was verified at the loader level and hotkey fix; a
  full live multiplayer session has not yet been independently validated here, so reports are
  welcome.

## Other mods and fixes

- Selected upstream VODKA fixes from v0.7.6-v0.8.1 are ported (see `UPSTREAM.md` and
  `CHANGELOG.md`); the full v0.8.x rebase remains tracked in issue #110 with no ETA.
- For legacy AVX1 / Sandy Bridge / Ivy Bridge CPUs, use `vodka-avx1.exe` and generate the title
  images with `tools\ivb\make-ivb-images.cmd` (`docs/legacy-avx1-cpu.md`). Mods that patch the
  title executable by exact original bytes can conflict with AOT-translated images; test mods
  with `LARP_NO_IVB=1` only on AVX2 CPUs, or report the incompatibility.
- Older GPU/driver-specific fixes and reported issues are in `ISSUES.md`.
