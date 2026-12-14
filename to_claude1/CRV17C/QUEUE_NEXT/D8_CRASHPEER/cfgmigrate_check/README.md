# Gemini README v3 item "settings file version migration": already built (no new code)
Checked 14 Dec on e7219965 + REVIEW_STACK v3 (cloud tree /home/user/w/x4v3).
- cfgmigrate_v70 (CRV04 C1) is in fps/systems/safe_cfg.gd: [meta] cfg_version, CURRENT 1, STEPS {0: _v0_to_v1}; save() upgrades older/unstamped files; a file stamped by a newer build is left as it is (read-only, one warning). data/v70/cfgmigrate.json ON.
- Gauge tests/v70savesafe/g_savesafe.gd (already in the tree). Measured now:
  - ON: 17/17 PASS, rc 0 (on.txt). C1-OLD: old no-[meta] file keeps every key, stamped v1. C1-FUTURE: v99 file refused (err 10), byte-identical, warned.
  - Red REACH_CFGMIGRATE_V70=off: C1-OLD and C1-FUTURE FAIL, rc 1 (red_cfgmigrate_off.txt).
- So the README v3 row "12 Save safety: .cfg version migration: not built" is stale. Suggest it reads "built: cfgmigrate_v70, gauge g_savesafe C1".
- Only gap: swreg entry cfgmigrate_v70 has no gauge/red fields. Proposed: gauge "tests/v70savesafe/g_savesafe.gd", red "REACH_CFGMIGRATE_V70=off".
- The other item, "native crash dump", needs a Windows C++ (GDExtension/DLL) build and a native crash to catch, so it cannot be done in the cloud: laptop/PC owed.
