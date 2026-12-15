# U4 (refill 30): crash-guard DLL symbols (PDB) + crash read-back. DONE (cloud); PC rows CS1-CS2 owed. 15 Dec, cloud.

## Problem
Every reach_soldier binary was linked with -s and no -g (godot-cpp default for non-dev builds), so the release crash-guard DLL has no
symbols anywhere: a crashtrail minidump or crash .txt only says "reach_soldier.dll+0x16f58". (Checked: today's DLLs carry no CodeView record.)

## Change (no game switch: build tooling only, nothing at run time changes)
- native/reach_soldier/SConstruct: `symbols=yes` option.
  - llvm-mingw (PC): `-g -gcodeview` + `-Wl,--pdb=native/source/sym/<lib>.pdb` + `/pdbaltpath:%_PDB%`, so the DLL names only
    "reach_soldier....pdb" (no user-folder path inside a shipped DLL). `-s` stays: lld still writes the PDB. DLL grows by 512 bytes (the RSDS record).
  - gcc mingw / Linux: `-g`, then objcopy splits DWARF to native/source/sym/<lib>.debug and leaves a .gnu_debuglink in the stripped binary.
- native/reach_soldier/build.sh: `symbols=${SYMBOLS:-yes}` (PC builds keep PDBs by default; `SYMBOLS=no` = old behaviour).
- tools/v70/crashtrail/crashread.py (stdlib + llvm-symbolizer/addr2line): reads a .dmp (exception + module list + stack scan) or a crash .txt,
  checks the dump module's GUID+age against the DLL and the PDB's own info stream (another build = PDB-MISMATCH, never a wrong name), prints
  `CRASHREAD frame N <module>+0x.. <function> <file:line>` and `CRASHREAD RESULT SYMBOLIZED|UNSYMBOLIZED|PDB-MISMATCH|NOFRAME`.
- native/NATIVE_STAMP.json restamped (source 1bca29ddbce0; SConstruct is part of the stamped source). Binaries carried over from S4 0.6:
  the SConstruct lines only act with symbols=yes. PC CS1 rebuilds + restamps anyway.
- Applies on REVIEW_STACK v7d + S4 motionfuse: crashsym_on_v7d_s4.diff (7 files, git apply --check OK).

## Measured (cloud)
- Code unchanged by symbols: tests/v70crashsym/codesame.sh, 11 release objects built symbols=no vs yes, disassembly + relocations identical
  (PASS). Red: one object rebuilt at -O2 -> FAIL exit 1 (logs/codesame.txt).
- Real crash, Linux: game process faulted on purpose (crashtrail FAULTM row) with a symbols=yes .so; crashread on its .txt:
  rcg_handler -> rcg_fault crash_guard_core.cpp:186 -> ReachCrashGuard::fault_for_test crash_guard.cpp:29 -> godot-cpp bind (logs/linux_readback.txt).
- Windows: release DLL + 6.5 MB PDB built in the cloud with clang 18 + lld (the llvm-mingw toolchain family) (cloud_build/). Wine aborts here, so the
  minidump was built by tests/v70crashsym/mk_dump.py in MiniDumpWriteDump's layout: frame 0 = rcg_fault(int) crash_guard_core.cpp:186.
- Gauge tests/v70crashsym/run.sh: DMP + TXT + LIN rows PASS. Reds: CS_RED=flip (dump from another build) -> PDB-MISMATCH FAIL;
  CS_RED=nosym (today's state) -> UNSYMBOLIZED, all 3 rows FAIL (logs/gauge_*.txt).

## PC rows
- CS1 (build, ~4 min): `native/reach_soldier/build.sh` (now symbols=yes) -> bin DLLs + native/source/sym/*.pdb; copy the DLLs into bin/,
  `python -I tools/v70/nativestamp/native_stamp.py stamp . reach_soldier <3 bins>` then `check .` GREEN. KEEP the PDBs with every cut
  (e.g. OneDrive Test Builds\<cut>\symbols\), never in bin/ or the export.
- CS2 (2 min, Git Bash): `CS_BIN=bin CS_SYM=native/source/sym tests/v70crashsym/run.sh` PASS (DMP + TXT). Then the real one:
  `GODOT=<console exe> tests/v70crashtrail/run.sh` (CT3) leaves native_crash_<pid>.dmp; run
  `python -I tools/v70/crashtrail/crashread.py --dmp <that .dmp> --bin bin --sym native/source/sym` -> frame 0 rcg_fault, RESULT SYMBOLIZED.
  llvm-symbolizer is in llvm-mingw's bin/ (put it on PATH or set LLVM_SYMBOLIZER).
- For a player crash later: ask for native_crash_<pid>.dmp + .txt, run crashread with the cut's symbols folder.
