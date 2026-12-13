# Sunday LAN cut runbook (prepared in the cloud 13 Dec ~03:45Z; the PC only runs it)
Cut 5 pm ET (22:00Z) Sun 13 Dec from the latest GREEN main tag. Sunday rule (plan section 1): a red or half-finished branch never goes in; finish it after the cut.
Files here: SUNDAY_LAN_manifest_DRAFT.json, bats/ (6 files), RISKS.md, CHECKLIST page for Costa.

## 1. What main should hold by 5 pm (in landing order)
| Item | State at 03:40Z | Gate to land | Bat/switch effect |
|---|---|---|---|
| main 24553a7d land-turrets-4 | ON MAIN | done | BASEGUN_V67 + S4GTURRETS_V67 bat lines dropped (folded) |
| lan_14 gauge + lan_15 fix + lan_15c (18 files) | applied UNCOMMITTED in x_rebuild_lane_lan; l15c greens part-red (see RISKS R1) | lan_15c steps 4-5 judged, then lan_11 steps 6-7 fold + land (land-lan-3b) | WIRE protocol 8-10 (host 10). Host + all joiners same cut |
| lan_16 | not run (diagnose only, no code) | none, it informs RISKS | none |
| lan_17 | NOT WRITTEN yet (LAN thread owns it) | whatever lan_16 finds | unknown |
| turrets_14 FORTWEAP | prepared, not applied | only after lan_15c is on main (shares survnet.gd); probe_fortweap 4/4, golden 6/6 | PLAY_SAFE gets REACH_FORTWEAP_V69=off (already in bats/) |
| earlyjoin_v69 / idclash_v69 | on main (land-lan-3a), data ON | done | PLAY_SAFE off lines (already in bats/) |
| dsg_03 | logic/look only, "do NOT land" | not for this cut | none |
| fps_19 / fps_20, rv_03, rv_06 | timed, wait for quiet block | only if green before 5 pm | none expected |
| flight / switch / overhaul lanes | see their state files | Sunday rule | if RR-SW1 data-defaults landed, bat lines become redundant but harmless |

## 2. Cut (PC runner, after Costa stops gaming, quiet check first)
1. `git -C Experiments\x_rebuild_2026-12-12\source log --oneline -1` -> cut sha + tag. Fill source_sha/source_tag/out_build in the manifest.
2. `git diff --name-status v69 <sha>` : A/M rows (minus tests/, tools/) -> overlay list. **D rows: list them** (land-turrets-4 deleted clip_basegun.gd + .uid). The V69 base pck still has them; confirm nothing loads them by folder scan, write the list into CUT notes.
3. git archive the overlay into Experiments\x_sunday_stage\files + CTR-01 binaries + land-crash-2 DLLs (same as LAN_READY2). Check the expect shas.
4. `python tools\buildloop\reach_build.py all <manifest>` (cut, firewall, rules, smoke PLAY + PLAY_SAFE).
5. Copy bats/*.bat (6 files) over the build's bats. Re-run `rule_checks.py boot` (lines only go down or are off) and record switch_count.json.
6. LAN smoke from the BUILD folder: headless pair, new port, joiner with NO code (beacon). Pass = "found host" + "welcomed", protocol host 10 (if 15c in), 0 SCRIPT ERROR, turrets match. Watchdog 400 s.
7. Copy the build to OneDrive\Project Reach\Test Builds\ and to the laptop (same folder name). Write README_SUNDAY_LAN.txt (what's in, PLAY_SAFE meaning).
8. Tell the coordinator: build path, sha, smoke lines. Coordinator sends Costa "Costa, play THIS one" with the local path.
Fallback if the cut is red: LAN_READY_2026-12-12_0629 (both PCs on it; old wire protocol, so nobody on the new cut).
