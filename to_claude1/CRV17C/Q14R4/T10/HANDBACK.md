# T10 OFF backlog remainder: 11 rows closed. 1 ON, 2 removed, 8 OFF with a dated deciding row; no row left without a date. (2026-12-14T17:59Z)
Base: the R2K stack (fec5a422 + GATES + FOLD1 + batch 2 b331d28c, commit ac90b50b). Cloud tree /root/w/t10s, branch t10s.
Combined: T10_ALL_on_r2k_stack.diff (4b5aa2ac, 10 files). The bfmantle and flightdmg diffs also apply clean on plain fec5a422. attack_jump needs batch 2.

| switch | verdict | evidence | diff |
|---|---|---|---|
| bfmantle_v66 | **ON** (PLAY_SAFE set "REACH_BFMANTLE_V66=off") | Its gauge was stale. Since spartanjump_v66 (#15) a plain jump reaches 2.33 m and lands on a 2.26 m housing with no climb, then W walks the body off. The gauge now uses the Grizzly's 2.77 m housing: MANTLE PASS. Reds mantle_none, mantle_short and mantle_ground FAIL. The other 37 bfflight checks are identical to the stack base (10 cloud-art fails, unchanged). Player-only hook (needs body.eye), so no soldier or golden change. | bfmantle_v66/ (40cbe80e) |
| attack_jump_v53 | **REMOVED** (dead flag) | On the stack, attack_on() returns true (attack_jump_v54 folded in batch 2), so no code reads the flag. ATTACKJUMP 4/4 and ATTACKFULL 5/5 pass, red nojump FAILs. SW2D 132/0. OLDMODEL identical to the base. | attack_jump_v53/ (0eef002a) |
| flightdmg_overlay_v67 | **REMOVED from data** (dev env) | A dev debug overlay, never for players. REACH_FLIGHTDMG_OVERLAY_V67=on still draws it (checked: data-only false, override true, env on true). OLDMODEL identical. The enginedmg f_overlay arm needs the Drawbridge glb, which is not in the cloud: PC row. | flightdmg_overlay_v67/ (148064c1) |
| objectives_v59, rungpreset_v59 | OFF, PC row **Wed 16 Dec** | Walk check run with both env on: DATA arm PASS 7/7 (red FAIL). The live arms see 0 soldiers in the cloud, red included, so they are blind here. PC commands in objectives_v59/HANDBACK.md. Not in the desert demo. | none |
| pathfix_v64 | OFF, retire **Mon 28 Dec** | Measured worse ON. Removal touches hot soldier path code (brain.gd, zone_map.gd), and the r7 path gauges can't run in the cloud, so it would be unproven on review day. r7 map only. | none |
| covenant_bays_fx07 | OFF, decide **Tue 15 Dec** with the PC tsv run | Its gauge test_covarmed is one of the 20 old combat reds waiting for that run (Claude1 17:07Z). Space layer. | none |
| tacmapreal_v69 | OFF, PC row **Tue 15 Dec** | Needs a windowed splat render. | none |
| hitlod_v66 | OFF, **tonight** AIBUDGET-DESERT, then Costa A/B/C | (the 15:55Z handback) | none |

Each row's verdict line is in CRV04/D/OFF/<switch>/STATUS.md, copied in <switch>/ here.
Not mine (Costa-asks set, another thread): flak, flux_charge, in_system_jumps, orbital_slots, fire_lanes, attack_land, buyold, squadmind, turnhold, drbc12, crossbow_merge.
Gates on the T10 tip: swreg GREEN; dupkeys has the same 20 reds as the stack (none new); exledger not on this stack.
PLAY_SAFE line to add: set "REACH_BFMANTLE_V66=off"
