# J5 lists: how every count was made (Fiction: a video game)

Tree: /root/w/j5 = v7b b41d8750 + J5 commit 2b43ff9c (`J5_on_v7b.diff`). PLAY_SAFE used: `CRV17C/REVIEW_STACK/PLAY_SAFE_cdd5b0f4_full.bat`.
Today 15 Dec 2026, current version v70 (register `current`). "Expired" = register `expires` <= 70 (the register's expiry is a version).

| file | rows | command |
|---|---|---|
| EXPIRED.tsv | 758 (690 switches, 68 control arms, 0 code) | `python3 -I tools/v70/swreg/swlists.py . --out <dir> --playsafe PLAY_SAFE_cdd5b0f4_full.bat` (cross-check: `python3 -I tools/v70/swreg/swreg.py expired . \| wc -l` = 758) |
| ALWAYS_ON_FOLD_PLAN.tsv | 984 (980 fold rows + 4 NOT-ALWAYS-ON) | same command (cross-check: `swreg.py count .` -> on 984) |
| CONTROL_ARMS.tsv | 291 lines (127 read, 1 code, 163 comment) in 145 files, 125 names | same command (cross-check: `grep -rnE 'REACH_[A-Z0-9_]*_CONTROL' fps client sim native` = 287 lines/142 files; the list also scans wfx01/ dfx01/ assets/ and `_CONTROL_REST`-style names, and skips the non-.gd backup `fps/v66/desert/anvil_layout.gd.pre_edgecaps68`) |
| tools/v70/swreg/expired_baseline.tsv (in the diff) | 758 | same command + `--baseline` |

Command output (SWLISTS lines):
```
SWLISTS EXPIRED 758 (switches 690, controls 68, code 0; demo_path y 437)
SWLISTS EXPIRED actions extend+date 2027-01-09 79, fold ON 621, remove dead 58
SWLISTS EXPIRED demo_path y unextended (= swreg check --strict RED count) 437
SWLISTS baseline 758 rows -> tools/v70/swreg/expired_baseline.tsv
SWLISTS ALWAYS_ON data-ON-everywhere 984, set off by a repo launcher 4 (hudcentre_v66:tools/buildloop/bats_lan/SURVIVAL_JOIN.bat; interpvis_v66:tools/buildloop/bats_lan/SURVIVAL_JOIN.bat; sightnative_v68:tools/buildloop/bats_lan/SURVIVAL_JOIN.bat; strike_v69:tools/buildloop/bats_lan/SURVIVAL_JOIN.bat), rows 984 (fold rows 980), batches 21, HOLD 256
SWLISTS ALWAYS_ON tiers F0-already-folded 17, F2-off-demo 303, F3-demo-hop 99, F4-demo-root 305, HOLD-demo-night 256, excluded 4
SWLISTS ALWAYS_ON rmflag_trap y 88, missing-OFF 664, golden high 0 medium 674 low 306
SWLISTS CONTROL_ARMS lines 291 (code 1, comment 163, read 127) in 145 files, 125 control names; read/code lines with no gauge 31
```

## Definitions (mechanical; code in tools/v70/swreg/swreg.py header + Readers class)
- **Reader** of a switch: a shipped code file (every .gd outside tests/ tools/, native .cpp/.h; comments and the generated v70 header
  skipped) with the name as a quoted literal or the token `REACH_<NAME>` (reader_how=direct); else a file naming its data json by
  `res://` path (reader_how=loader). Control arm: files naming it. Code entry: its register `files`.
- **Demo path**: a reader in the roots `fps/systems/demo.gd, fps/merge02/, fps/v58/, fps/v66/, fps/v67/, fps/v69/, fps/v70/, native/`
  (demo_via=root), or a .gd a root .gd loads by literal `res://...gd` (one hop; demo_via=hop; this is how fps/v68 sightnative etc. come
  in). The full res:// + class_name closure from demo.gd reaches 1,484 of 1,750 scripts (useless as a filter), so one hop only.
- **Written extension** (schema, optional per register entry): `"expiry_ext": "YYYY-MM-DD"` + `"expiry_reason": "<10+ chars>"`.
  None set today (swreg.json not edited).
- **Proposed actions (EXPIRED)**: `fold ON` 621 (ON everywhere, not off in PLAY_SAFE / a launcher / a golden pin); `extend+date 2027-01-09`
  79 (PLAY_SAFE fallback, launcher off/on, mixed data, or a control arm whose gauge still uses it); `remove dead arm` 58 (folded already,
  OFF in data and every launcher, or a control arm no tests/ file names). No row is acted on: owner rule 14, Costa OK owed.
- **rmflag_trap** = y when the missing-flag default found for that switch is ON (`get(name, true)` in a flags loader, `var v := true`,
  or `get("<name>", true)` at the read); `missing_flag_reads_as` gives ON / OFF / ?.
