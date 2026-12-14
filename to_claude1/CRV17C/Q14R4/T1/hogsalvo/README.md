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
