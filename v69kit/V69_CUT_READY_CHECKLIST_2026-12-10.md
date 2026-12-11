# V69 cut-ready checklist (10 Dec 2026, thread "Prepare the V69 build"). Fiction: a video game.
Don't cut until tonight's PC rows and timing are in. Manifest: `V69_FOLD_MANIFEST_DRAFT_2026-12-10.json` (v2; v1 kept as `_v1_`). Cloud dry run: `v69fold_facts/D_dryrun_2026-12-10.md`. All 39 steps applied cleanly in order on fold2, with no conflicts and no anchor misses.

## Apply order on the PC fold tree (V68_2-based fold3)
1 UNSTICKEXC → 2 FFXGAPS FIX1 → 5a PC_BATCH 08 (handover + dive hunks; **normalise the bfflight.json diff to LF**) + 08c → 5b MOTH_V68d (**copy `tree/`, not `putback/`**; mo00 must say 5/5 MASTER) → hovertrim → spreadpairs (`--apply`) → hexgrid → stallflight v1.4h → rolltakeoff v1.7 → boost v1.1 → baserespawn → airbal (let its patcher copy its files) → tiltsafe v1.3 → elevup → crewfix → groundsweep v1.4 → beetlefix → bayexit → firetime (`--apply`) → vehsmoke v7.3 → wreckrest → blastwall → mothp3 → hoverweight → dbslide → tacmapreal → tankfollow (`--apply`) → strike → labelfix → [block OFF: shottri chain, R4B_NOZZLE, CRUSHCOVER, E2HOLD ADD2] → import pass (reach_ai in extension_list.cfg; ridgefix pngs; mothp3 glbs; strike png) → stage without *.bak / *_bak / *.orig.

## Switches ON. Each waits on the PC result in the right-hand column
| switch(es) | package @ commit | PC result still owed before ON |
|---|---|---|
| UNSTICKEXC | abl6f3 cc32335 | none (green 09:10Z); u0/u3 + HUNT-A1 on fold tree |
| FFX02 childfollow/shearpose/crumpledark | 0y9lg8 a38cc8d | FIX1 wreck row; V69 perf gate |
| **Flight four**: STALLFLIGHT + FREEFALL + ROLLTAKEOFF + ROLLLAND (+BFNOQ) | piabfw 6b9f12a (v1.4h) / 3da4a94 (v1.7) | R4-R10 (sf_fly, sf_engine, sf_handover, R8 arms, frame time, core gate) + rolltakeoff desert rows from the ridgefix strip + frame time. **All four or none.** If red, use PLAY_OLDFLIGHT.bat |
| HOVERTRIM | 4i8amc c5ca73e | mo01 on + red, e2_recover/rot_r6 same on/off, core gate (must be ON whenever any Moth/hover switch is ON) |
| BASERESPAWN | hjkn4q 45494be (+c4fed6b) | none (PC green) |
| ELEVUP | 3t3808 daf53b6 | none (PC 13/13) |
| FIRETIME | b71d6a1 | none (PC green) |
| KILLCREDIT, RIDERFIRE, TANKGUNNER (crewfix) | leokbs 2be11da | AIBUDGET/profrow timing tonight (logic 5/5 done) |
| ROCKFIT, SHIPCOLL (+citycoll/towercoll in data) | a0xi3g e787d74 | GSWEEP AnvilWallChunk red resolved + frame-time hold |
| BEETLEFIX (data says false: set env ON) | mkb27a 8beacd4 | PC fold row |
| VEHSMOKE + VEHSMOKE_MORE (both ON in data) | 4nxrjn **01c03a6** (v7.3: Leech fire scale + hull-snap wait; v7.2 Antelope cowl default; contains v6 ce0a30c) | v7.1 PC rows (VSM-ONHULL, 10 craft rows) + night timing hold with many craft burning |
| AIRBAL | iuyg9h 337823b | engine-pool rows on full tree + feel row (numbers OK'd by Costa) |
| TILTSAFE | 189tuf ec4bc2e (v1.3 incl. v1.2) | gauge + red, Crossbow/Hawk hover rows, hold-E flip row, core gate |
| BLASTWALL | a5huwo c5c0b72 | ABBA timing (ON within 2%) tonight |
| DBSLIDE | 4n09lc e294601 | P3 frame-time hold at the crash site |
| MOTH: NOHANDOVER, JETSTALL_NODOUBLE/ONEGEE/CRAFTSTALL + MOTHP3 | MOTH_V68d 751ead66 + i0fyf3 30acade | hovertrim rows above, mo00/mo01/mo08/mo12 + red mo04, mothp3 import + probe + draw/frame timing. Moth is skipped by stall flight (banshee=1) |
| FLYIN (PLAY.bat only, as V68_2) | 652bki 982515e (v1.2) | P2 gauge + P3 frame time |

## Coming: speedrule_v69 (Costa wants it ON in V69)
- Being built by the speed-ruling thread (/mnt/project-files/speedrule-v69/). Default ON, and the switch stays for rollback. It waits on Costa's ground-vehicle mapping, and its PC rows run after tonight's quiet run ends (~00:10Z).
- Before the cut: fold it after boost (it most likely meets stall flight, rolltakeoff and boost speed data), run its --check on fold3, then run the flight-four rows again with it ON.

## Folded OFF
- **wreckrest_v68** (4nxrjn 01c03a6, same commit as smoke v7.3): disabled parked craft stay where they stood and sink onto the sand. OFF, pending Costa; PC_ROWS.bat in the package. Cloud dry run: applied clean after everything else; it shares mgr.gd/deadstick.gd with tiltsafe, vehsmoke, CRUSHCOVER and E2HOLD, and all still check clean.
- **labelfix_v68** (z13f7s 53cae62, #118 tac-map labels): folded OFF; flip `REACH_LABELFIX_V68=on` once tonight's PC_ROWS.bat pass (ri_labelfix LABELFIX-INGAME PASS, reds off + LABELFIX_CONTROL=nomove FAIL). Cloud dry run: applied clean after everything else; it shares tacmap3d.gd with hexgrid + tacmapreal, and all three still check clean.
boost (Costa's strength card open), hoverweight (rows + Costa's Drawbridge tuning), tacmapreal (rows, timing, Costa's look), bayexit (P2/P3), tankfollow (tf1-tf6), strike (V70), hexgrid (stills), spreadpairs (timing), shot bodies + R4B nozzle + CRUSHCOVER/E2HOLD (drop the block if the PC core gate is red), S4GTURRETS off in every bat.

## Notes from the PC queue (10 Dec 20:36Z)
- Core gates for all new packages run as ONE `--core` run on the fold3 tree after the cut, with every new switch off (about 6 h). This replaces the per-package "core gate" items in the table above.
- tiltsafe `--revert` restores the hooked files only. It leaves fps/v68/tiltsafe/, data/v68/tiltsafe.json and tests/v68tiltsafe/ behind. If tiltsafe is pulled, delete those three by hand (they do nothing with the hooks gone).
- Rolltakeoff v1.7 + tiltsafe v1.3 rows are queued tonight (x_cppnov / x_pcbatch, REACH_BFNOQ_V66=on). The tiltsafe flip row uses real keys: hold E 1.25 s rights it, a tap doesn't, with a no_e red.

## Bastion greybox: FOLD1209_PCb (Costa YES 10 Dec 20:44Z)
- What it adds: G5 rifles, the Mammoth GB3/GB3b/GB3c greybox and squadslot. `mammoth_greybox_v68` goes ON; set rifles_g5_v68 and squadslot_y_v68 as Claude 2's fold note says. It was functional-green on the PC on 10 Dec at 02:18Z. Its tool `apply_fold1209.py` and files are on Claude 2's laptop and the PC, not in the cloud, so it was NOT dry-run here. I did a static check against its manifest instead:
  - 6 of its 9 edited files are at FOLD1209's own base on fold2 (guns.json, nav_desert.gd, deswalk.gd, commit.gd, mind.gd, squad.json).
  - **Two differ from its base:** fps/v64/guns/loader.gd (fold2 ced65eb9, its base d066c48b) and tests/operational/test_old_model.gd (fold2 cc5dd989, its base 8ea8a057).
  - **One is shared with V69:** fps/v58/squad_v58.gd is at its base on fold2 (15dd9645), but bayexit hooks it first (to 19d529c5).
- Order: fold it LAST, after strike and before the OFF block. Run `apply_fold1209.py --check` first; the tool is anchor-checked and stops if already applied. If an anchor misses in squad_v58.gd or loader.gd, merge those hunks by hand. Then run the import pass (new glbs).
- Rows on fold3: OLDMODEL1209 PASS + its 3 reds, RIFLEPROBE + reds, GB3C probe + red, SQUADSLOT cost, and bayexit's squad rows again.

## Smoke update
- Antelope front cowl picked (10 Dec ~20:44Z): now vehsmoke v7.3 01c03a6 (supersedes b118edb and d4a4418; in the table above).

## Pending Costa
- Nothing open (Bastion answered yes).
