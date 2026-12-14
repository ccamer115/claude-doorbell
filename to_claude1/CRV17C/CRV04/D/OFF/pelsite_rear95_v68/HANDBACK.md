# #95 wreck rear bay: pelsite_wreck95_v66 + pelsite_open95_v66 + pelsite_rear95_v68 -> ON (one diff for all three). 14:27Z 14 Dec (date -u), cloud, main fec5a422
Why ON: Costa, 5 Dec 23:54Z: "I couldn't get into the rear bay ... an invisible wall, even if I crouched". His standing rule is NO INVISIBLE WALLS; openings stay open, crouch ~1.0 m. All three fixes were built 1-8 Dec (#95 v2/v3, REAR, EDGECAPS 95e) but stayed OFF in data, so main still has the wall. EDGECAPS_V68 (the 95e crease caps) is already ON and only acts on Rear95Ramp, so on main it did nothing.
- What each switch does:
  - wreck95: the wreck collides with its drawn LOD0 surface, not the old boxes that filled the bay.
  - open95: the torn-open hull LOD0 at the bay mouth.
  - rear95: a walk-only (layer 512) ramp up the sand lip, with edge caps.
- Diff: sha256 3fabbeaa, 2 files. data/v66/desert/desert.json (3 flags true) + new gauge tests/v70pel95/g_pel95.gd.
- Gauge PEL95: ON PASS 4/4. Ramp95 6,036 tris on layer 512, Rear95Ramp on layer 512, 13 edge caps (the 95e set), open95 true. Red (REACH_PELSITE_WRECK95_V66=off REACH_PELSITE_REAR95_V68=off) FAILS 4/4.
- Cloud limit: the wreck glbs are not in the cloud, so the drawn-surface collision and the crouched walks are PC rows. The gauge runs setup()'s ramp tail (same switch tests, same calls) because setup() stops at the first missing glb.
- Earlier evidence (EDGECAPS_V68_95e, 8 Dec, cloud replay on the PC's own collider dumps): 0 lip stops in 1,112 crouched lines with 95e (95d: 3; caps off: 6 of 51).
- PLAY_SAFE lines: PLAY_SAFE_lines.txt (3 lines; please add to the bat).
- Golden: boot_world in the cloud is unchanged (the crash site does not build there: no glbs). On the PC, boot_world WILL move: the crash-site StaticBody/CollisionShape counts change (drawn-surface trimeshes in place of boxes, + Ramp95/Rear95Ramp). Declare it with this diff (intended: the fix itself).
- Deciding PC row + date: LIP95 row 01g (EDGECAPS_V68_95e/ROWS_95e.md, crouched walk-in, PASS = 0 lip stops, 0 locked) + a frame row at the crash site ON vs off. Tue 15 Dec by 14:00Z.
  - If 01g fails, the switches stay ON and 95e caps get a fix, because the old boxes are the invisible wall. The only way back is PLAY_SAFE.
