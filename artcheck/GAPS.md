# #53 Approved review pages vs the game (Claude1 audit, 29 Nov 2026)

Fiction: Project Reach is a video game.

## Read this first
- **Compared against:** `x_desertperf_base_20261129T1911Z` (its MANIFEST by path and sha256, plus the switches and desert play rows in the PC tree it was cut from, `Experiments\x_desertperf_2026-11-27\source`, read as it stood during the audit).
- **The laptop master was not read.** Anything Claude2 built may already be folded there.
- **Nothing was run.** "IN" means the files are present and the switch or row turns them on. It does not mean verified working. No fresh-checker pass.
- **Not exhaustive.** Covers roughly 19 to 29 Nov from the Astra ledger, GUESS_STRIKE_LOG, Claude2 job files and handbacks, lane notes, and a few page databases. Not every artifact page was opened. Most pages tried had no database, so their picks come from written relays.
- The desert hills layout and V62 to V64 items were not checked one by one. The 12 playtest patches in `claude1_patches\` are bug fixes waiting to be folded, not approved pages, so they are not listed.
- "Owner" is a suggestion.

- **Snapshot check:** the play-row menu, the cited switch files (vulghost, desert, crash, cobralock, vehsweep, elephantfix, dfx01) and the crash `mgr.gd` are sha-identical to the base MANIFEST.
- **How "missing" was tested:** by sha256 against every file in the MANIFEST where noted "hash", else by file name or code search only ("by name"). A renamed or re-exported file would pass a name search.
- **Hold lifted (29 Nov 22:32Z):** Costa ruled that the existing and approved art stays in the game, under new names (a renaming system is to come). The earlier hold on art, sound and look fixes no longer applies. Where a row says "On hold (see above)", read it as released.

## Gaps, biggest first

### Check this first: Ghost + Vulture fixes are in the build but switched off
`x_vulghost` (Costa's 28 Nov playtest asks, including "10x better" Vulture engines). The code **is merged into the base** (the Claude1 delta README confirms it; this differs from the "never merged" note). All six switches (`ghostfix`, `hoverproxy`, `vulfix`, `vulguns`, `vulengines`, `vgwarm`) are false and no desert row sets them, so none of it plays. Cheapest item here: row env only (checklist #1, #19, #35; J-95 has a hoverproxy delta). It came from playtest asks, not an approved review page.


| # | Approved item (page / pick) | Status | Where the work lives | Fix, suggested owner |
|---|---|---|---|---|
| 1 | **Elite redo, all ranks** (ELT-01 pages; Nuke Bearer "looks good" 29 Nov 12:09Z). Major and Ultra were accepted by default | MISSING (hash: 0 of 82 loose and 0 of 76 sampled zipped GLB/audio in the base) | `Experiments\ELT-01 Chat 1..5 ...\stage\` | Install (Rule 5), new Elite rig, bind. PC, heavy |
| 2 | **Firebase buildings** (pages 7UnPW8mPn3aiBi8EHDwFq9 and C4TfsvxwR4qVf8nxLsV8Xm: ALL APPROVED 27 Nov): Command, Barracks, Armory, Reactor + arcs, Research, Shield Tower + FX, Sensor footprint, Air Pad, Supply Depot, Depot | MISSING by name for the buildings (hash: only 2 of 192 and 5 of 187 GLB/audio in the R2/R3 drops are in the base, not identified; likely wall kit) | `Astra Drops\DFB-01\Wave 1B Round 2/3\`; Command had a later Forerunner-artifact note | Install and bind on the Anvil layout (J-11, J-22). PC |
| 3 | **Desert daylight rig** (page 6RQqtV826LE6NxcHy2vDW6; 29 Nov 18:03Z "I like it. Let's implement it.") | MISSING (no deslight files) | `x_deslight_2026-11-29`; `LANE_HANDOFFS\lighting\` | Fold with old rig on a toggle. Its draws (976 to 1,045) were over the 1,000 cap. Claude2 (checklist #54) |
| 4 | **Weapon FX round 4** (J-72, approved 29 Nov 16:38Z; 14:39Z "lets throw them in game"): 450 m/s tank shells, Grizzly = Scorpion shell, 1,000 m/s bolts, rolling smoke, orange Sabre and Longsword tracers (J-50) | MISSING from the PC base (no UNFLAT code) | `deliverables\J-20261128-72`, `-50` | Confirm on the laptop master, else fold. Claude2. Later bolt passes J-78/J-80: no approval found |
| 5 | **WFX-01 Phase 1: eight player gun shots** (25 Nov "Love it. Approved") | MISSING (by name): the base `wfx01\` has no player-gun folder; no install under Official Sprites. A hash pass found some P1 zip members elsewhere in the base (13 of 55 GLB or audio members in the zips sampled, not identified), so some sounds may be shared | `x_desertperf_wfx_2026-11-28` (`wfxgun_v66`, packages in `stage\p1`) | The desert full bind is held on the clips page (55oHoY6A8i7CYQyUiQWRmF, ask k-wfx01clips). PC |
| 5b | **WFX-01 Phase 3, 19 vehicle weapon packages**, incl. the **Wolverine rocket salvo** (checklist #20). Stage 2 REVIEW.md: Costa approved the presentations through Round 4 | MISSING (by name): base `wfx01\` has no wolverine, warthog, rhino, elephant, gungoose, AA Wraith, spectre, shadow, prowler or chopper folder. Only the Cobra pair is in. A hash pass found some members elsewhere in the base (34 of 75 in the zips sampled, not identified) | `Astra Drops\WFX-01\Phase 3\Stage 2\Wolverine AA Missiles\wolverine_aa_missiles_WFX_Stage2.zip`; approved clip `...\Phase 3\Round 3\Wolverine AA Missiles\Wolverine_AA_Missiles_WFX_R3.mp4` (Round 4 has no Wolverine folder). Also unpacked in `x_desertperf_wfx_2026-11-28` (`wfxbind3_v66`, `wfxmissile_v66`) | On hold (see above). Claude2, J-97 |
| 6 | **Playable-crash pieces:** crater on a steep dive ("I like the 250 mile an hour crash thing"), dive-and-stop (29 Nov 18:02Z "looks great"), CFX-01 explosion, wing and boom break-off (VDMG-02 Addendum A, A + Stage 2 accepted), baked crash motion (J-39 "looks great") | PARTIAL: Pelican model, Addendum A art, wreck site and `crash.json` core are in. `crashbake_v66` is off; no `breakup77`, `wingsplit` or `cfx01` code; `mgr.gd` has no crater or impact_fx code | `claude1_patches\crash_fold\`; `v66_lane_CRASHDESERT2` | Fold crash_fold (run `--import` once), then J-94 bakes. Claude2 (#56, #59). The dirt-touching-hull and walk-out-slope asks are still open |
| 7 | **Elephant R6b** (page CcEqQwRQLTQ8KuRhnKoQUk: size A, stairs B, fold-out arms A + AA missile turret on deploy, collision A) | MISSING: the game binds the bigger `M313_Elephant_R5d.glb`; no R6b file. The wall gate picks assumed the small hull | `Experiments\N21 R6 Elephant light carrier 2026-11-27` | Model arms and turret, refit collision, bind. Note Costa OK'd the R5d hitbox "for now" on 28 Nov. Claude2 (#52, J-90) |
| 8 | **Sirens and klaxons** (ALM-01 Stage 2 UNSC + Covenant, 26 Nov "Sirens approved", bind next build) | MISSING (hash: 0 of 12 zipped sounds in the base; the base's `alarm` paths are the older V63/V65 AI alarm; no Official Sprites install) | `Astra Drops\ALM-01\Stage 2\` | Install and bind. PC, light |
| 9 | **UNSC base weapon heads, 7 + pilot** (J-18, 29 Nov 11:57Z "these look great") and **Onager** 5.5 m breech, -3 to +22 deg (J-79, "Approved", ready to fold) | MISSING (hash: 0 of 70 and 0 of 7 zipped GLBs) | `deliverables\J-20261128-18`, `-79` (the J-79 Onager replaces the J-18 one) | Install and bind on the Hex Foundation. PC |
| 10 | **D77 Pelican lighter olive repaint** (J-84; 29 Nov 18:28Z "looks great") | MISSING: 0 of 4 J-84 GLBs match. The base's `d77_paint.gd` is the older vertex-colour switch-on fix | `deliverables\J-20261128-84` | Fold together with the gear-bay panel removal he asked for next (J-88, #34), under the daylight rig. Claude2 |
| 11 | **Vulture R3 retracting gear** (page Te3uf9n6ZgBsLedwLjDJ3n db: q1 A approve, q2 A install after PC merge, 29 Nov 11:22Z) | MISSING: 0 of 5 GLBs match | `deliverables\J-20261128-54` | Install and bind. PC |
| 12 | **Cobra railgun** (J-67 r3 shot, kept as approved in the J-76 job: deployed-only, spear round, 3,000 m/s) | PARTIAL: `cobralock_v66` and `wfx01\cobra_siege_railgun` are in; no J-55/J-67 railcore code found by file name | `deliverables\J-20261128-67`, `-76` | Check the laptop master. J-76 impacts and R6 model: approval not found. Claude2 |
| 13 | **Nuke Bearer lair** (J-73 page, picks 29 Nov 18:26Z: all stars, vehicle B) | MISSING (hash: 0 of 30 zipped GLB/audio) | `deliverables\J-20261128-89` | Fold with Elite art (row 1). PC + Claude2 |
| 14 | **3D tactical map, styles A + C, and map orders** | PARTIAL: code and map models are in (`style_start` A), but `TACMAP3D` is on only in the "3D tactical map" test row and `TACORDERS` only there too; the play rows lack both | base, `data\ui\tests_menu_v59.json` | Add both to the play rows after a perf check. PC, light (#42) |
| 15 | **Forerunner story sites** (J-13: Forerunner sites and Pelican site approved; Covenant listening post struck) | PARTIAL: Pelican crash site is in (J-32, hash 9 of 9 GLBs); the relic and artifact sites were not found by name or layout | `deliverables\J-20261128-13` | Place the Forerunner prefabs. PC, light |
| 16 | **Desert rocks, warm bleached colour** (DFB-01 Wave 1 R2 forms + R3 colour approved 27 Nov) | CHECK: the game loads `assets\candidates\astra\dfb01_r1\` (Round 1 candidates). Not compared by colour; code may retint | Wave 1 R3 archived under `Archive\Astra Drops DFB-01 rounds 2026-11-27\` | Compare, then install the approved set. PC, light |
| 17 | **UNT-01 Round 2 units** (approved 27 Nov) | MISSING (hash: 0 of 65 GLB/audio in the UNT-01 drops) | `Experiments\UNT-01 ... 2026-11-26\` | Confirm which units R2 covers, install, bind. PC |
| 18 | **The Rim map layout** (locked 28 Nov 15:10Z) | NOT IN: the base height map differs from `x_desert_rim`. Terrain was still in review (Rim v4 Walkabout) | `x_desert_rim` | Wait for the terrain sign-off, then fold. PC |

## Hit boxes and explosions, by name
- **Craft hit boxes** (Wave 1, "Craft hitboxes look good", installed 26 Nov): collision files are in the base.
- **Elephant hit box** (VDMG-01 R2, "good with the hitbox ... for now"): installed and bound.
- **VDMG-01 other vehicle hit boxes and damage states:** NOT an approved set. Round 3 REVIEW says art approval pending; Costa accepted only the Wraith and Shadow intact fit misses. Hash: 1 of 99 drop files is in the base.
- **Prop explosions** (pages Rigvd3iEuiUDKFnMqFuuSP, YKW5Ve8cHDgomBVUz1vYtq; PRP-01 R4/R5): no approval found.
- **Explosion kit J-74 / CFX-01:** the crash_fold README calls cfx01 "the approved explosion"; Costa's own pick was not found. Not in the base (row 6).

## Related, but no clear approval (do not count as approved)
- **Elephant climbing** (page QRCndB9J51g3RMxunkeEtA: speed B 0.8 m/s, pods A, but "still seems very cheap"): not in the base. `x_elephantclimb_2026-11-28\patch`; a corrected version was awaited.
- **Spire** stage 1c: shield, size, tower and room layout approved and locked. Design stage only, not due in the game yet.
- **Plateau kit** (J-12, "I like the way this looks") led to the wall-tier library (J-29); not due as bound art yet.
- **SPT-01 Spartan body:** no verdict found. `playerbody.gd` is in the base; which model it draws was not checked.
- **SHP-01 ships:** design direction approved only.

## Checked and present in the base (files + switch; not run)
- N21 vehicles (23, with the R5d Elephant, see row 7), Wave 1 flight craft, final FPS guns
- FMX-01 and FMX-02 HUD art; WFX-01 Phase 2 vehicle FX
- DFX-01 ship damage FX (`dfx01_v66` on)
- D77 AIR-01 R4 Pelican and VDMG-02 stage files
- Pelican crash site and trench (`PELSITE` on)
- Wall kit R4/R4d files (bound on the Elephant wall-drop line; full base rings not checked)
- 84 footstep sounds and ground skin (`groundskin_v66`, `groundstep_v66` true)
- Sandstorm (`desstorm_v66`, `desstorm_calm_v66` true; storm view matches the lane overlay)
- Cobra lockdown (`COBRALOCK` on), vehicle sweep (30 of 31 patch files identical; the one that differs is a test; play rows turn its switches on)
- Elephant playtest fixes (`elephantfix` flags true)

## Review pages with no row above (not opened, or no verdict found)
From the first 150 titles in the artifact list (older pages were not listed): Covenant bolts (Fable pass, Halo-style vibrancy); Covenant Buildings pilot and R2; Spire slice, 1d and blockout reviews; Sabre R1; Hawk Polish and Flight Speeds; Aircraft weapon FX audit (row 4); Explosion feel; Cobra r2/r4/railcore (row 12); Mammoth planner; Vehicle mass sheet; Heavy orbital missile; Pelican crater fireball; Vehicle weapon FX R1/R2; Forward+ Test; Desert Rim and Rim Dressing reviews; Desert Shot Effects (row 5); Map-view vehicle models; Plateau Kit; Crash bake, pitch and clip pages; UNSC Base Gun Review; Ancient Ruin Kit; Desert Wreck Hulks; Desert Firebase Rock Spires and Hills; Walker Foot Planting (rows turn WALKERFEET on); Spartan Armory, Armor board and Player Body; Plasma Emplacements; Nuke Bearer R1/R2 and unit design; Elephant Climb (above); DFX-01 R1 to R3 (final is in); N07 Model Check; SHP-01 and AIR-02 pages; Prop Explosions; Guns review (finals in); V65-era pages. Several may hold approvals this audit missed.
