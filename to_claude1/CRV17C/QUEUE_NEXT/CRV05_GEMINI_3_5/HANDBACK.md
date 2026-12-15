# CRV-05 Gemini items 3 + 5: bombroof_v70 and splashstarve_v70 (both ON), cloud, base v7a (11273cdc + REVIEW_STACK_v6v7a)
De-dup: neither item is in the Astra CRV-05 risks 1-10 (CRV05/DEDUP.md) nor CRV03_FINDINGS_AND_FIXES.md: both new. Names: Gemini's names already match (Dragonfly, Firebase).

## Item 3: Dragonfly bombs pass through roofs, buildings, bridges -> bombroof_v70
- Cause (confirmed in code): surv.gd _tick_bombs (host) and survnet.gd's joiner bomb tick burst a bomb only at p.y <= Terrain.height_at; no world query. A bomb over Firebase Command, an Anvil roof or a Gash bridge falls through and bursts on the sand inside.
- Fix: each tick the bomb's step (old -> new position) is one ray on layer 1; the first StaticBody3D hit is the burst point (0.5 m back along the normal). Craft/vehicles on layer 1 are stepped over (the bomber at release; aircraft keep the old rule). No static hit = the old height-map rule. Host and joiner use the same call, so both burst on the same roof. blastwall then shelters people under the roof.
- Gauge tests/v70bombroof (real surv.gd drop_bomb + _tick_bombs, real bodies): ROOF 8.50 m, BRIDGE 30.50 m, CRAFT 0.50 m (stepped over), OPEN 0.50 m: PASS. Red (-- off / REACH_BOMBROOF_V70=off): ROOF and BRIDGE burst at 0.50 m: FAIL, RED OK.
- Cost: one ray per live bomb per tick (gauge: 1,574 rays for 4 bombs from 220 m).
## Item 5: zero splash near dense walls/rocks/wrecks -> splashstarve_v70
- Cause (confirmed): SoldierHits.shape asks the world (minus layer 32) with max_results and RETURNS when the world alone fills it, before any soldier hit box is tested. Callers at 64: vehicle_v58 shell splash, hog_v58, gunlook salvo, vulguns.
- Fix: the soldier boxes are always tested and get their own max_results (world part keeps its cap; the answer can hold up to 2 x max_results). Callers loop the whole array or check is_empty().
- Gauge tests/v70splashstarve (real SoldierHits.shape, sphere r 8, mask 1|4|8|32, cap 64, stand-in soldier box among real static pieces): DENSE 70 pieces -> 64 world + 1 soldier box PASS; CAP PASS; SPARSE 10 pieces -> 10 + 1 PASS. Red: DENSE 0 soldier boxes FAIL, RED OK.
## Real run (cloud survival peak, 20:00 + 150 s, nolose): SURV-PEAK PASS, Dragonflies up 10, no new SCRIPT ERROR (the one get_width error is the boot's, pre-existing). Bursts on real roofs were not counted (no log line); the PC row runs the same peak.
## Gates on bombroof+splashstarve (clean worktree): swreg, dupkeys, playsafe (240), v70hdr, u5scan, growscan, gaugecov, comdrift, flagdoc, exledger, deadcode, rmflag GREEN. one_damage: 1 new = fps/v70/bastion/aa.gd:242, pre-existing, not mine.
## Files (this folder; SHA256.txt)
- item3_bombroof_on_v7a.diff (on v7a).
- item5_splashstarve_on_v7a+item3.diff (on v7a + item 3) and item5_splashstarve_on_v7a_alone.diff (on v7a alone; only the swreg hunk differs).
- items3+5_combined_on_v7a.diff.
- PLAY_SAFE_11273cdc_v7_gemini35.bat = v7 bat + set "REACH_BOMBROOF_V70=off" + set "REACH_SPLASHSTARVE_V70=off" (after BOMBFX). Does not carry gearspawn's line (that is in LANCE_FIX's bat).
- PC_ROW_GEMINI_3_5.bat: both gauges + reds + the survival peak row on the PC tree.
## Owed: PC row; a LAN pair check that host and joiner burst on the same roof (same code path, not run on a pair).
