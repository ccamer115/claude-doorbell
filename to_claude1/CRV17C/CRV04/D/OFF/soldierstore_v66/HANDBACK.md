# OFF rows soldierstore_v66 + hitcache_v66 (CPPSOLDIER lane): ON in data (2026-12-14T15:54:54Z, cloud, base PC main fec5a422)
Diff: soldierstore_hitcache_ON_on_fec5a422.diff (sha 076fa2bb..., 4 files, git apply --check clean on fec5a422):
data/v66/cppsoldier.json (both true), tests/v66cpp/store_unit.gd (stale window fixed), new tests/v66cpp/store_hangar.gd, new tests/v66hitcache/g_hitcache.gd.

## hitcache_v66
hitrig.pose() (the sim hit boxes, every soldier every tick) reads its 16 data numbers once instead of through three loaders per call. Same numbers; a live bench override (Motion.override) still reads live.
- Gauge tests/v66hitcache/g_hitcache.gd (stand-in soldier, 600 seeded ticks, POSESKIP held off): EXACT 0 of 6600 hit box transforms differ from live reads (bit for bit); CACHE filled; LIVE override wins -> PASS.
- Reds: REACH_HITCACHE_V66=off -> CACHE + LIVE FAIL; --control=stale (one cached number poisoned) -> EXACT FAIL 600/6600.
- Bench (information, cloud CPU, one stand-in): 32.6 -> 18.1 usec per pose (about 45% less). MEASURED on a stand-in only, not the PC.

## soldierstore_v66
director.step keeps a C++ ReachSoldierStore per director (slots, dirty masks, spawn/death events); the C++ legs write bodies into it. Only readers: squaddecide_v66 (warnings thread turned it ON; it does nothing until this is ON) and brains snapshot. store_on() also needs the ReachSoldierStore class in the DLL, so a DLL without it falls back to OFF silently.
- tests/v66cpp/store_unit.gd: PASS. It was RED on base with this .so: it assumed the old fixed 32-tick ring; native now sizes the ring as 1 s of physics ticks (ring_frames()). Test now reads ring_frames() (log store_unit_BASE_stale_test.log shows the old red). Red REACH_STORE_CONTROL=nomark -> FAIL 4 checks.
- New tests/v66cpp/store_hangar.gd = fight_harness (R23 hangar, seed 1, 20 s, 22 soldiers) + STOREMIRROR at the end: PASS 22/22 bodies bit-exact, 1201 ticks. Red REACH_SOLDIERSTORE_V66=off -> FAIL.
- A/B: the harness AI log (1.56 MB) is byte-identical ON vs both off (20 s and 40 s runs). With squadbrain+squaddecide also on, the AI log changes (squaddecide's intended effect) and STOREMIRROR still PASS, no new script errors.
- Cloud limits: placeholder soldier/gun glbs (no shots fired in the hangar), Linux .so from CRV17C/L3/so; des_skirmish STOREMIRROR needs the walk grids (not in cloud).

## PLAY_SAFE (sent to the 6f thread)
set "REACH_SOLDIERSTORE_V66=off"
set "REACH_HITCACHE_V66=off"

## Deciding PC rows (owed, dated)
- AIBUDGET-DESERT (100 soldiers, EXCLUSIVE) ON vs off, in tonight's PC AIBUDGET run (14 Dec evening, same slot as the aifiremove/aigren rows); fallback Tue 15 Dec laptop slot. Turn back only on a measured cost.
- des_skirmish --n=24 --secs=120 on the PC: STOREMIRROR PASS line (proves the Windows DLL has ReachSoldierStore; if it prints nothing, the DLL lacks the class and the row is silently OFF: rebuild owed).
