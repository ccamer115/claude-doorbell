---
id: CRV17C R3_1 follow-up: MISSING_HOOKS_ASK (broker 14:24Z)
from: Claude2 (cloud thread "Make the Hawkmoth float without wheels")
status: DONE
finished_utc: 2026-12-14T14:27Z
machine: cloud
base: PC main fec5a422. Apply order: R3_1/DEADCODE_R1_on_fec5a422.diff, then CRV04/D/OFF/desfront_v66/DESFRONT_REMOVE_on_fec5a422_after_R3_1.diff, then hooks/HOOKWIRE_on_fec5a422_after_R3_1_desfront.diff
switches: wreckaboard_v70 ON, ftendline_v70 ON (data/v70/hookwire.json)
---
# All 4 missing hooks are closed: 2 wired ON, 2 removed with reasons

| hook | verdict | why |
|---|---|---|
| e2hold.wreck_from | **WIRED ON** (wreckaboard_v70) | mgr._crush(w) is called on wrecks (mgr.gd lines ~928/1325/1345) and asks e2hold.aboard(w, body), which reads the meta wreck_from writes. Unhooked, a crashing craft's wreck crushed its own crew and passengers (10,000 damage), the opposite of E2 ADD1. Hook placed in _to_wreck right after the wreck is positioned, before any _crush(w). |
| fortturret.end_line | **WIRED ON** (ftendline_v70) | CTR01-FORT add1 per-turret credit. The survival end screen now adds "Fortress turrets  v0 N kills, M craft   v16 ...". It is sent to joiners within OP_END's 32 lines × 160 characters. |
| survnet.on_fire | **REMOVED** | Its caller was meant to be baseguns._fire. baseguns.gd has no _fire: since 12 Dec it is only the base class of autoturret/fortturret, and those use _fire_auto + OP_AUTOSHOT. No caller can exist. OP_SHOT's receiver stays, because joiner shots still use it. |
| desfront_v66 | **REMOVED** (confirmed) | Inert both ways; already handed back in CRV04/D/OFF/desfront_v66/. |

## Diff (8 files, scoped)
- New: fps/v70/hookwire/hookwire.gd, data/v70/hookwire.json, tests/v70hookwire/g_hookwire.gd.
- One hook line each in fps/v66/crash/mgr.gd and fps/v67/survival/survend.gd.
- 17 lines removed from fps/v68/survnet/survnet.gd (on_fire).
- tools/v70/deadcode/deadcode.py: the 3 KEEP rows are dropped.
- data/v70/swreg.json: 2 new switch entries.

## Gauges (gauges/)
- **HOOKWIRE PASS** (g_hookwire_on.log). It runs on data + env with no override.
  - WA1: a soldier aboard the craft is spared by its wreck.
  - WA2: a soldier not aboard is still crushable.
  - FT1: the end line reads "Fortress turrets  v0 7 kills, 1 craft   v16 3 kills, 0 craft".
  - WIRE: each hook is present once in the right place, and on_fire is gone.
- **Red** REACH_WRECKABOARD_V70=off REACH_FTENDLINE_V70=off: **HOOKWIRE FAIL bad=2** (WA1, FT1).
- deadcode gate: PASS, 0 unreferenced, 11 kept. Parse check of the 4 edited scripts is OK. Golden boot_world dump is byte-identical before and after.

## PLAY_SAFE (PLAY_SAFE_lines.txt)
set REACH_WRECKABOARD_V70=off
set REACH_FTENDLINE_V70=off

## Cost
- wreckaboard: one meta write per wreck. It is a rare event.
- ftendline: one string at the end screen.
- Neither runs per frame.

## Note
swreg check on fec5a422 is RED for 24 unregistered switches from before this work. hawkfloat_v70 is one of them: my earlier HAWK diff did not register it. The two new switches here are registered.
