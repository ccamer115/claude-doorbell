# Rocket Warthog J-97 salvo on the hog's real gun path (2026-12-14T17:51Z, date -u)
Finding (T1 REVIEW_25 row 4): the warthog_rocket salvo_6_heavy bind (Costa FULL binds 16:38Z) never ran. The Rocket Warthog is a Warthog variant: its gun is fps/v58/hog_v58.gd, while GunLookJ97.fire_tick/step were only called from vehicle_v58.gd.
Fix: 04_hogsalvo_rocket_warthog_after_T1_03.diff (sha256 5041c756..., 4 files, +149/-3). Apply after REVIEW_STACK + T1 01-03 (apply-check OK).
- hog_v58.gd: preloads GunLookJ97; the variant adopt sets the bind's vehicle side (actor_id = variant row id, astra = model, muzzle_nodes = [MUZZLE], display_name); _tick_turret: from the GUNNER seat a bound gun owns LMB (fire_tick), the variant's own gun fires only when it does not; GunLookJ97.step every tick; _play_shot(where, sound := "") takes the salvo's launch sound (vehicle_v58's signature; the old one-arg calls are unchanged).
- Only warthog_rocket is bound among hog variants (Gauss/Troop have no bind; the Coyote warthog_lrv is a vehicle_v58 package, unchanged). The standing Warthog has actor_id "" (never bound).
- No new switch: salvo_v66 + salvofire_v70 gate it; PLAY_SAFE REACH_SALVOFIRE_V70=off already in the bat = the variant's own rocket gun as before.
Gauge tests/v70hogsalvo/g_hogsalvo.gd (real HogV58 + real data row + real bind table; stand-in rover body/model nodes and stub game):
- arm on: HS-0 ROW, HS-1 BIND, HS-4 DRIVER (driver seat fires none), HS-2 OWNS (6 rockets in 2 s, own gun silent), HS-3 LANDS (5 blasts) = PASS (fixed_on.log).
- arm off (REACH_SALVOFIRE_V70=off): HS-OFF 0 rockets, own gun fires = PASS (fixed_off.log).
- RED: same gauge on the stack WITHOUT the fix: HS-1/HS-2/HS-3 FAIL (red_prefix_stack.log). Control --control=unbind on the fixed tree: FAIL (3).
- Parse check bad=0.
Owed: PC look check of the ripple on the real M12R model (cloud has no glb; muzzles MUZZLE_A1..B2 fall back to the weapon MUZZLE if the model lacks them).

## 05: the other Warthog binds (18:03Z, date -u)
Check (coordinator 17:56Z): LRV rotary and Gauss recoil.
- warthog_lrv rotary RUNS: the Coyote is a vehicle_v58 package (data/v58/req.json spawn factory_veh.gd), whose tick calls GunLookJ97.fire_tick/step. Not a hog variant. No change.
- warthog_gauss recoilfeel was INERT, twice over: (1) the Gauss gun is hog_v58._fire_variant, which never called the recoil; (2) recoilfeel only plays through V64's WfxRecoil.kick(), which returns early for an id with no data/v64/wfx.json "recoil" row, and there was none for warthog_gauss.
- rhino recoilfeel was ALSO INERT for reason (2): no wfx recoil row (only scorpion and grizzly had one). Found while checking; same family of bind.
Fix: 05_gauss_rhino_recoil_after_04.diff (sha256 f788599f..., 3 files, +68/-3; apply after 04, apply-check OK):
- hog_v58.gd: WfxRecoil preload; the variant adopt also sets turret_node / barrel_node (recoil.gd's names); row = {length 6.06, width 3.43} (N09 M12 hull extent, I2_BUILD_MANIFEST); _fire_variant calls WfxRecoil.kick(self) (no-op for a variant without a row: only the Gauss has one); _process calls WfxRecoil.tick.
- data/v64/wfx.json recoil rows: warthog_gauss (GUESS, lighter than the Scorpion; hull rock comes from recoilsusp's tracked_light class) and rhino (GUESS = the Grizzly's heavy-tank row).
- Switches: vrecoil_v64 + recoilfeel_v66 (both ON); no new switch. PLAY_SAFE: REACH_RECOILFEEL_V66=off / REACH_VRECOIL_V64=off are the existing off lines, if 6f carries them.
Gauge arm gauss (same file): RC-1 BIND, RC-2 KICK (2 gauss shots, 2 vrecoil + 2 recoilfeel kicks), RC-3 ROCK (hull mesh moves, back at rest after the window), RC-OTHERS (LRV path + rhino row) = PASS (fixed_gauss.log). Red: the stack without 04/05: RC-1..3 + RC-OTHERS FAIL (red_gauss_prefix_stack.log); --control=unbind FAIL (3).
Owed: PC look check of the Gauss Warthog and Rhino kicks (GUESS numbers; cloud has no models).
