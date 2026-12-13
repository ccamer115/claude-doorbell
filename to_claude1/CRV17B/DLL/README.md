# K1: Windows DLLs for reach_sight 1.1 (CRV17B/1 sightcast) and reach_soldier with poseguard (CRV17B/2), cloud-built 13 Dec ~18:35Z

Result: all 4 DLLs (debug + release for each library) built cleanly and pass the PE check. The red control fails as it should. They have NOT been loaded by Windows Godot: Wine aborts on start in this sandbox ("free(): invalid pointer", even for `cmd /c echo`). The first real proof is the NOERR / sightcast / poseguard rows on the PC.

## Files (copy into <game>\bin\, replacing the old DLLs)
- reach_sight.windows.template_debug.x86_64.dll / ..._release...
- reach_soldier.windows.template_debug.x86_64.dll / ..._release...
- SHA256.txt has the hashes. The file names match the `windows.*` lines in bin/reach_sight.gdextension and bin/reach_soldier.gdextension. No .gdextension edit is needed.

## Source and toolchain
- Source: native/reach_sight and native/reach_soldier from 8d973774 + I5 v3 (the v3 stack holds both the sightcast and poseguard source changes). main 895bbfae changes no native/ or .gdextension files.
- godot-cpp c83a65144f (the same pin as the laptop). The API json is dumped from official Godot 4.7.2 (sha in logs/toolchain.txt). Flags `-ffp-contract=off -fno-fast-math` come from each SConstruct.
- Compiler: Ubuntu mingw-w64 GCC 13 (posix), `platform=windows use_mingw=yes`, NOT llvm-mingw. The llvm-mingw release download is blocked here: the GitHub API and release pages for that repo are refused by this session's access rules. The DLLs link libstdc++/libgcc statically; the only imports are KERNEL32.dll and msvcrt.dll, both Windows system DLLs. The laptop's llvm-mingw build is still a fine fallback if the PC rejects these.

## Checks (check_pe.sh, logs/)
- For each DLL, check_pe.sh checks:
  - PE32+ (Magic 020b), x86-64, DLL characteristic set (0x222e).
  - The .gdextension entry_symbol is exported (reach_sight_init / reach_soldier_init, the only export).
  - Every import (111 sight, 119 soldier) resolves against the export tables of Wine's msvcrt.dll/kernel32.dll, and there are no non-system DLLs.
- Green: `check_pe.sh <dll dir> <bin dir>` gives K1PE RESULT PASS (logs/green_pe.log).
- Red: `--red` (wrong entry symbol + one fake import) gives FAIL (logs/red_pe.log).
- Content checks by strings:
  - The sight DLLs carry "reach_sight 1.1", so the sightcast version gate will accept them.
  - The soldier DLLs carry the set_guard / get_stale / get_skipped bindings (poseguard).
- Not byte-identical to any laptop build (different compiler); expected, see native/README.md.

## PC steps
1. Copy the 4 DLLs into bin\ and check the hashes.
2. Run the CRV17B/1 Windows NOERR row and the CRV17B/2 poseguard gauge with the switches on, then with env off.
