# R10 Astra-side prep: a-redo6, a-skn01, a-f2, a-ff, a-dmg. Claude2 cloud, 14 Dec 2026 (updated 13:20Z after ASTRA_PACK). Fiction: a video game.

## Verdict
- **a-redo6: CLOSED-already-landed on Astra's side.** Cicada R10 + Dragonfly R6 approved 10 Dec, DST-01 R3 approved 9 Dec (verbatim lines in briefs/a-redo6_CLOSE.md). Rim tunnels: no verdict on record in the cloud = BLOCKED-needs PC/Claude1 (name it or drop it). Binds of the three approved drops = PC rows.
- **a-skn01: DONE (brief ready to paste).** briefs/ASTRA_PASTE_a-skn01_RESUME.md. Drawbridge Stage 2 already approved 10 Dec (Claude binds, PC row); next Cicada then Dragonfly, one at a time (Astra ~13%). No Spirit skin. Texture budget = source set, FLAGGED.
- **a-f2 / a-ff (FBC-01 round 2, final + holo FX) and a-dmg (craft damage FX if needed): BLOCKED-needs Costa** (re-date to Astra's reset or cut; Claude1 asked him).
- UNT-01 R2 stays unbound.

## PC rows owed
1. Run tool/astra_bind_check.py on Astra Drops VDMG-02\Cicada\Round 10, EWV-01 Dragonfly Round 6, DST-01 Round 3 (`--prop`), SKN-01 Drawbridge Round 6; bind each behind its own REACH_<NAME>_V70 switch.
2. Name the rim tunnels verdict (or drop it from a-redo6).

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

## Hand-back
- a-redo6: CLOSED-already-landed (Astra side); rim tunnels BLOCKED-needs PC (no verdict on record); binds = PC rows.
- a-skn01: DONE (resume paste written; Drawbridge approved, bind = PC row).
- a-f2, a-ff, a-dmg: BLOCKED-needs Costa (re-date or cut).
