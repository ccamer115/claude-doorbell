# R10 Astra-side prep: a-redo6, a-skn01, a-f2, a-ff, a-dmg. Claude2 cloud, 14 Dec 2026. Fiction: a video game.

## Verdict: PARTIAL. Bind tool DONE; per-job briefs BLOCKED-needs PC (Claude1) for the job specs; finishing the art BLOCKED-needs Costa (re-date or cut)
- The tracker (RED_ITEMS_2026-12-14.md section B) gives one line for all five: "Astra-side but C2 can prep briefs/binding ... all stalled by Astra
  usage; Astra now ~13%". The job text, target asset, round and Costa's notes for each id live on the PC tracker/Astra folders, which this cloud
  thread can't read (not on sync, not in /mnt/project-files, not on main 3b73c817). I did NOT guess briefs: a wrong Astra brief costs Astra
  usage that is already at ~13%.
- What is prepared now and works for all five drops: the bind gate below, plus the per-id stub that says exactly what is needed to finish it.
- The tracker's own deadline table already flags this group: "NO: Astra art is at ~13% usage; art cannot finish. FLAG: either re-date to
  Astra's reset or Costa cuts a-f2/a-ff/a-dmg." That call is Costa's.

## Bind gate (DONE, tested)
`tool/astra_bind_check.py <unpacked drop> [--prop]` (Python 3, no packages). Checks before any binding:
LOD0/LOD1/LOD2 present with falling triangles; one *_COLLISION.glb with 5-20 hulls (1-20 with --prop, S-09); CURRENT.json/MANIFEST.json sha256 matches
every file and lists every .glb; PROVENANCE says "original" and names no copied source (art rule: original designs only, never bind a package built
to copy a specific existing game); no .glb over 50 MB, no .blend/.fbx left. Prints `BINDCHECK: PASS|FAIL`.
Checks run (synthetic drops, cloud has no Astra glbs): green PASS; red 1 (LOD2 removed) FAIL; red 2 (provenance says ripped) FAIL; red 3 (one byte
changed after the manifest) FAIL.
How a drop gets bound once it passes: copy to assets/astra/<JOB>_<ROUND>_CANDIDATE/ with CURRENT.json (zip path + zip sha + per-file sha, as
DRB-01_C12_CANDIDATE on main does), status "CANDIDATE: not approved by Costa", switch the game to it only behind a new REACH_<NAME>_V70 switch,
default OFF until Costa approves the look (art is his call; switch goes ON with a PLAY_SAFE off line after the OK).

## Per id: what Claude2 needs to finish the brief/binding
| id | likely subject (GUESS from the id, not confirmed) | needed from the PC/Claude1 | then Claude2 does |
|---|---|---|---|
| a-redo6 | an Astra redo round 6 of an existing model | job file + Costa's notes on round 5 + round-5 drop path | write the round-6 Astra paste (ASTRA_PASTE format of CRV02), bind gate on the drop |
| a-skn01 | first skin/texture pass (SKN-01) | target model id, skin reference board, palette ruling | brief + bind (material slots, texture sizes in the gate) |
| a-f2 | FF2-related (terrain rocks? J-42 FF2 rocks thread exists) | confirm subject + FF2 spec | brief or close as covered by J-42 |
| a-ff | FF family (FF3? J-41 thread) | confirm subject | brief or close as covered by J-41 |
| a-dmg | damage-state models (destroyed/damaged variants) | which vehicles, stages, Costa's 1 m tolerance rule (J-117) | brief: stage list, collision per stage, bind gate per stage |

## Hand-back
- a-redo6, a-skn01: BLOCKED-needs PC (job specs on the PC tracker); bind gate ready.
- a-f2, a-ff, a-dmg: BLOCKED-needs Costa (re-date to Astra's reset or cut, per the tracker's own flag) and the specs above.
