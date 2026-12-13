# CLOUD_CHECK hf_01e (HITFILL_V70 rev e): independent cloud run, Claude2, 13 Dec 2026 ~15:45Z

Verdict: **PASS on every row that can run in the cloud.** I found no BAD case. Rows that need the PC (bot, golden, LAN, unit tests with real assets) were not run here. They are listed below as NOT RUN.

Setup: official Godot 4.7.2-stable linux x86_64, headless, on a 4-core cloud box.
- Models: `Highborn_R7_1_Penitent.glb` (sha 7095daa8...) and `Highborn_R7_8_ThroneGuard.glb` (05b775b0...) from `J-20261128-108_highborn7_pc_2.zip` delta. `cov_elite.glb` (ba0e1845...) is `assets/candidates/astra/d06_t3` from ARTCHECK_1_elites.zip.
- Code: the package's own `files/` (all 9 SHA256 OK). I also checked the diff against base `source_b0b31650_tracked.zip`.

| Row (hf_01e.md) | Result | Measured |
|---|---|---|
| SHA of 9 files | PASS | `sha256sum -c SHA256.txt`: 9/9 OK |
| Diff vs base | PASS | `git apply --check` on b0b31650: clean, 7 files, +92 -7. After applying, all 7 files are byte-identical to `files/`. Every added line is marked `# V70 HITFILL`. Note: the diff leaves out the 2 new files (hitfill.gd, hitfill.json). They are only in `files/`, so the PC must copy `files/` and not just apply the diff. |
| PC1 parse check | PASS | `--check-only` on b0b31650 + overlay: **8** .gd files are clean (hf_01e says 7, but hitfill.gd makes 8). The only errors are the missing Linux GDExtension .so files, which is expected in the cloud. |
| PC1 bot 0 SCRIPT ERROR | NOT RUN | PC only |
| Cloud proof (t4.gd) | PASS, exact match | 329,751 paths (9 runs x 36,639). Standard-hit changes **0**. New miss->extra: hitscan **2,953**, round300 **2,860**, bolt40 **2,276**, grenade **2,072**, slow6 **2,031**. These match the claimed numbers. Took 174 s. |
| Blasts/shape skip extra boxes | PASS | The t4 shape-sphere section (sorted part lists) had 0 changes in all 9 runs. |
| PC2 OFF arm (data flag false) | PASS (cloud harness only) | Set hitfill.json `hitfill_v70: false` and ran t4 on Penitent pose 0: **0 changes** on all 36,639 paths. The real golden 6/6 is PC only. |
| Box build | PASS | Penitent and ThroneGuard: OFF 10 boxes, ON 14 (Chest, Neck, FootL, FootR). cov_elite d06_t3: OFF 10, ON 12 (Feet only, because that glb has no Chest/Neck nodes). |
| Box sizes (rest pose) | info | Chest 0.90 x 0.88 x 0.58 m, top 2.631 m. Neck 0.50 x 0.42 x 0.45, top 2.484. Feet 0.19 x 0.51 x 0.48, top 0.532. About 25% of points inside the extra boxes are also inside a standard box (123/500 Penitent, 133/500 ThroneGuard). That is harmless: by the rule the standard box wins, and t4 confirms it. |
| LAN world.gd top | PASS (static) | Highborn top is now 2.6 + 0.15 = 2.75 m, which is above the highest box at 2.631 m. Other types in data/merge02/soldiers.json are 1.83/1.95/1.4/1.6 m; +0.15 stays under 2.4, so they keep the old limit. Side note: even the OFF standard boxes reach 2.54-2.59 m, so the old flat 2.4 already rejected some top-of-head claims on Highborn. The fix covers that too. A live joiner probe is PC/LAN only (NOT RUN). |
| Other `.hitboxes` users | PASS (read) | director.gd:519, crew_v58.gd:931 and tankgunner.gd:128 only add RIDs to exclusions, so extra boxes are excluded too, which is correct. soldier.gd:397 clears the layer on all boxes at death, extra boxes included. hitrig.gd:54 mirrors every box by its parent part. I did not run it; worth one determ row on the PC. |
| PC3 probes ON vs OFF (turret rounds, shells per rank) | NOT RUN | PC only. t4 covers stepped 6/40/300 m/s and grenade arcs. |
| PC4 unit tests | NOT RUN | They need real assets and the GDExtension. The filter edits parse cleanly and count only `fill != true` boxes. |
| PC5 / PC6 | NOT RUN | PC/LAN |

## Red controls (seen failing on purpose)
1. **Look-ahead removed** (`_fill_ahead` returns false), t4 on Penitent pose 0: **650 BAD standard-hit changes**. Examples: grenade Torso->Chest 126, ArmL->Chest 108, ArmR->Chest 98, Head->Chest 77; bolt40 Head->Chest 63; slow6 Head->Chest 63, Head->Neck 24. So the harness catches the step-early bug, and the 0 in the real run means something.
2. Parse red: one broken line added to hitfill.gd makes `--check-only` print `Parse Error: Expected parameter name`. The file was restored afterwards (sha 261c4349 again).
3. A third variant (extra boxes compete like standard ones) gave exactly the same 650 BAD as red 1, with no hitscan BAD. So on this grid the look-ahead is the guard that matters, and the extra boxes never sit in front of a standard box along a full ray.

## Not changed / nothing pushed
Scratch was in the container only. Nothing was pushed or written outside this file.
