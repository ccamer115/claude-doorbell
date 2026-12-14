# T1 self-review round 2: next 25 hunks (late arrivals first). Fiction: a video game.
Tree: cloud /root/w/t1 branch t1r2 = REVIEW_STACK + T1 01..03 + R3_17 caps_v70 + tilecap_v70 + skyskip_v70 (the refresh queue order) + T1 04.

| # | Hunk | Risk class | Verdict |
|---|---|---|---|
| 1 | skyskip refresh(): a skipped body dropped out of keep too | hot path, perf | FIXED 04: a craft cruising at the skip line (~150 m over rolling ground, +-3 m bob) freed its ring on each crossing and rebuilt it next tick: 410 tile builds in 10 s vs 27 with the switch off. Now a skipped body keeps the tiles it already has; only new builds are skipped. Row S3 added; REACH_SKYSKIP_CONTROL=churn FAILs (410); fix PASS (27). S1 bombers unchanged (off 1484, on 27); dive lead at 0 deg improved 179 -> 286 frames. |
| 2 | tests/v70skyskip/run.sh, tests/v70tilecap/run.sh | tests that cannot fail | FIXED 04: both piped Godot into grep, so the exit code was grep's (the S3 FAIL above exited 0, log kept). set -o pipefail: tilecap red now exits 1, skyskip control/red exit 1. |
| 3 | caps_v70 swreg entry missing | gate | NOTE for the refresh: swreg RED "no entry: switch caps_v70" until a gate-fix entry is added (same as sharecap). PLAY_SAFE_fec5a422_full.bat has no CAPS / TILECAP / SKYSKIP off lines yet. |
| 4 | caps / g_caps warnscan | gate | NOTE for the refresh: 3 new warnings (caps.gd:57 int division, g_caps.gd:23 tr shadow, g_caps.gd:52 int division). Mine (g_skyskip S3) are clean. |
| 5 | caps trim_tracks (squad_v58 tracks) | memory | SAFE: only test harnesses read tracks; trims in one slice at keep*1.25 (amortised). The fx tracks arrays elsewhere are different lists. |
| 6 | caps prune_marks (surv _stale_mark) | memory, shared state | SAFE: only FREED ids are erased; Godot ids carry a sequence, so a freed id never returns. Pooled (not freed) soldiers keep their entry (bounded by the pool). |
| 7 | tilecap trim LRU | memory | SAFE: live tiles never evicted; the new tile is touched first, so it is the newest idle entry; T1/T2/T3 PASS, red (off) FAILs. |
| 8 | tilecap LRU meta vs groundstamp cache drop | memory | NOTE: the groundstamp path drops idle shapes without erasing their LRU rows; orphan rows are bounded by the map's tile count (Vector2i -> int). Not a leak. |
| 9 | skyskip velocity from position deltas | hot path | SAFE: first sight and teleports read as fast = tiles at once (safe side); dive rows PASS. |
| 10 | trebmissile salvo cadence | damage | SAFE: n rounds per n/2 * cd = the old pair every cd (same damage per minute); hatch held open while busy. |
| 11 | trebmissile arc: host + net ghost | net | SAFE: both sides compute T from the same from/to; joiner apex seed differs (salvo counter not synced), cosmetic only. |
| 12 | trebmissile impact blast on net copies | net | SAFE: visual + sound only; damage stays in the host _land path. |
| 13 | rotaryfire_v70 look-only arm | gameplay | SAFE: fire_tick returns not look_only; off = the vehicle's own gun, barrels only spin/heat. |
| 14 | rotary rounds -> craftguns._land | damage | SAFE: stale collider checked, UNSC victims filtered, credit -1000 is right because only the player-occupied seat feeds cmd.fire. |
| 15 | salvofire_v70 Wolverine replaces its AA cannon | gameplay | NOTE (Costa's ruling 16:38Z): the 12-rocket salvo lands splash at the aim point; whether it still kills aircraft is a PC look row. |
| 16 | warthog_rocket salvo bind | inert code | Handed on: the C++ thread ports the J-97 hook onto the hog (round 1 finding). |
| 17 | hourtwo_v58 retire (36 files) | removals | SAFE: values moved to nightfix.json; covered by rmflag gate 02. |
| 18 | R2N tier 2: 13 dead call sites | removals | SAFE: no reference to _hull_cuts / _cut_shape / MapfixBApply left; --import 0 errors. |
| 19 | R2N tier 2b onebuilder fold | removals | SAFE: sim r7_on() no longer reads the old gauge pin, so the FPS and sim can no longer disagree (tier 1 mixed state closed). |
| 20 | R2N 7 deleted scripts | removals | SAFE: no runner, CI row or bat names them. |
| 21 | deathsnd body_sounds_ok clears player step/land events while dead | shared state | SAFE: the only other reader (demo.gd hard landing damage) does not matter once dead. |
| 22 | audio.gd reloadfill_v64 / feel_director feelbloom_v64 folds | removals | SAFE: both were true at fec5a422 (removed_flags ledger). |
| 23 | basegunsnd / craftgunsnd voices | memory | SAFE: WfxVoices cap. |
| 24 | turnhold_post_holders to control, squadmind_v59 proof remove | removals | SAFE: rmflag gate PASS; control env registered in swreg. |
| 25 | tests/v70stallpair/run.sh | tests that cannot fail | NOTE: a print-only runner (on and off rows, judged by reading); not exit-coded by design. |
