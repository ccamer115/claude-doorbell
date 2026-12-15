# P1 / S9: blind CRV-05 re-score of PC main 40c89b29 (cloud, 15 Dec ~08:05Z)

**86 / 190 = 45.3 / 100.** I2 on v7b gave 93 / 190.
v7d is not cut yet: REVIEW_STACK/v7d holds only its bat. So this scores the current PC main **40c89b29** (11273cdc + MAIN_11273cdc_to_40c89b29.diff.gz), which holds v6 to v7c.1, Jolt, norev, M1 and N1.
Method: the same as I2. Four fresh reviewers, barred from /mnt/project-files, did a static source trace, cited path:line at 40c89b29, and ran no Godot. Area files are alongside: A_areas_1-5.md, B_areas_6-8-10.md, C_areas_9-11-12-18.md, D_areas_13-17-19.md.

## Read this before comparing numbers
- **It is NOT a regression.** The two scores come from two independent blind panels, and per area they move by plus or minus 1 to 2 between panels. Every area that dropped (6, 7, 8, 9, 12, 18) was marked down for findings that were already true at v7b:
  - 18: T_VHIT has no seat or weapon check, and T_CHAT has no role check.
  - 6: the shader cache is off and the ceiling is 140.
  - 8: the 100 ms brain wait.
  - 7: soldiers are not pooled.
  This panel read deeper there. Nothing in those areas got worse.
- **Many fixes are not on 40c89b29 yet**, so the reviewers counted them as still open:
  - J4: tier parser, respath, goldens in CI. The panel cites ci/v70_tier.py:56-58 and crushcover.
  - J5: swreg expiry gate. The panel cites "758 EXPIRED then GREEN".
  - J7: demo export preset and V70 metadata. The panel cites export_presets packing everything.
  - K1 and K2.
  - O1: bodyguard (the panel's #1 correctness finding, world.gd:1542/1570/1620), dropcmp and datalits.
  - N12 claimtime (the panel's backdated hit time) and savehard, if those threads' diffs aren't on 40c89b29 either.
  Landing those should lift 9, 15, 16, 17 and 18 by about 1 each.
- Up on v7b: 13 measuring (+1, perfmon), 14 logging (+1, crash guard), 15 testing (+1).

## Scorecard (v7b I2 to 40c89b29)
| # | Area | v7b | now | main reason now |
|--:|:--|--:|--:|:--|
| 1 | Architecture | 3 | 3 | 1,059 switches with the off arms kept; director.step calls about 20 version hooks; 8 tuning overlays (demo.gd:99-106) |
| 2 | Code craft | 3 | 3 | string/meta state; baselines grandfather 135 reader copies and 502 per-tick loads |
| 3 | Calls | 4 | 4 | world.gd:800 load() 20x a second; desfar string keys per soldier; cpp.gd packs 19 props per call |
| 4 | Tuning in data | 5 | 5 | feel constants are literals (soldier.gd:472/476, director.gd:547); values come from overlay chains |
| 5 | Built for full game | 4 | 4 | ceiling 140, not 200; 200 x per-soldier _process; dictionary snapshots |
| 6 | Performance | 5 | 3 | 140 ceiling unproven at 200; shader cache off (project.godot:46); 424 per-tick loads in the baseline |
| 7 | Memory | 6 | 4 | caps after the fact (growcap); no soldier pooling; per-think maps in brain_core |
| 8 | Threading | 7 | 5 | the main thread can wait 100 ms on the pool (brains.gd:82-93); 3 workers rebuild the same maps |
| 9 | Correctness | 6 | 5 | freed body in the hit claims (O1/N8 fixes this, not landed); T_CHAT has no role check |
| 10 | Determinism | 6 | 6 | tick-chosen answers; stuck-pool fallback timing; baseguns seeded from node names |
| 11 | Networking | 6 | 6 | netred2 drops delivered reliable packets; lanbind refuses 169.254/IPv6 LAN |
| 12 | Save safety | 7 | 6 | no .tmp recovery or fsync; ship_pilot/navbake written in place |
| 13 | Measuring | 4 | 5 | perfmon p50/p95/p99 and per-peer RTT/loss, but never written to disk |
| 14 | Logging | 5 | 6 | crash guard plus died-run logs; release DLL has no symbols; 540 bare prints |
| 15 | Testing | 4 | 5 | 112 ON/red pairs; full tier with art not run (109 rows owed); tier parser (J4 not landed) |
| 16 | Dead code | 3 | 3 | swreg "758 EXPIRED" then GREEN (J5 not landed); deadcode scans v66-v70 only |
| 17 | Build and upkeep | 3 | 3 | main_scene is the RTS app.tscn; export packs everything (J7 not landed); art and toolchain outside git |
| 18 | Net/cheat safety | 7 | 5 | T_VHIT has no seat/weapon check (300 dmg/s from anyone within 600 m); survnet what==3 has no LOS; backdated hit time |
| 19 | Files and secrets | 5 | 5 | personal profile path in about 150 tracked files, some packed; root scratch tracked |

## Second pass: the weakest 4 areas (all at 3), 3 cheapest moves each
**1. Architecture**
- Bake the 8 tuning overlays into one tuning file. S
- Give director.step an explicit phase list. M
- Retire expired default-ON switches, hot files first. This is the J5 fold plan, batches B01-B13. M

**6. Performance**
- Turn on the shader cache at project.godot:46 and re-run the warm-ups. XS (needs a PC frame row)
- Run the PC survival host with 6 joiners at total_max 200 and commit perfmon p50/p99/hitches (C20 row). S-M (PC)
- Replace the 45 'tick' rows of per-tick load() with preload/PerfLoad, starting with spawnhitch.gd:105-112. M

**16. Dead code**
- Land J5: the expiry gate is RED on new expiries. Then fold B01 (K5, ready).
- Widen deadcode.py SCAN to v58-v65, client and sim, in report mode. S
- Approve the deadfiles list: 8 DEAD and 48 TESTONLY files, on Costa's OK under rule 14. S

**17. Build and upkeep**
- Land J7: the demo export preset with V70 metadata and an include filter.
- Point main_scene at the desert entry, or have the demo preset run main.tscn, and add an upkeep row for it. S
- Archive the root scratch files and refresh README / START HERE. S (list in J7/ROOT_DEBRIS.tsv, on Costa's OK)

## New findings for the queue (not in N2 as far as I can tell)
- T_VHIT vehicle hit claims check neither seat nor weapon class (vehnet.gd:1507-1564). airclaim covers only survnet's air path.
- T_CHAT is handled on the host without a role or roster check (session.gd:604-622).
- netred2 drops reliable packets after ENet has delivered them, so they are never resent (netred2.gd:132-162).
- lanbind refuses link-local 169.254.x.x and IPv6 LAN, which breaks two PCs on a cable with no DHCP (lanbind.gd:73-89).
- The T_VIEW diagnostic is always on, at about 180k script iterations a second on the host (world.gd:95, 841-966).
- ci/v70_tier.py counts a crashing red as "biting" (:57, :82). J4 fixes the SCRIPT ERROR half; the crash-as-red half needs checking.
- The release crash-guard DLL is built without symbols, so minidumps won't decode.
