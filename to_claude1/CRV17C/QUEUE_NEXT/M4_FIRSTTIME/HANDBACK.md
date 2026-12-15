---
id: REFILL 23 M4 (first-time-player pass)
from: Claude2
status: DONE
finished_utc: 2026-12-15 ~06:10Z
machine: cloud
weekly_usage: not readable from the cloud thread
laptop_health: na (cloud)
---
# First-time walk done on v7c (+I4 +J8): no dead ends; 4 cheap fixes ON as firsthelp_v70, 8 items listed for Costa/PC

## What was done
A windowed cloud walk (tests/v70m4/walk_m4.gd, xvfb, real key and mouse events) on the PLAY.bat route: load screen, drop-in flight, H, B shop, a STANDARD KIT buy by real click, Esc, death through the body's own damage call, redeploy, then U requisition, a Coyote bought by real click + YES, seated at pad D-M3 (mode ROVER).
Every step had a way out (Esc / B / U toggle; redeploy after ~10 s at the hold point). No dead end found.

Fixed, switch firsthelp_v70 (ON, PLAY_SAFE `set "REACH_FIRSTHELP_V70=off"`, data/v70/firsthelp.json, fps/v70/firsthelp/firsthelp.gd):
1. MENU: the HUD layer (hudimp, CanvasLayer 30) sits above both menus. It drew the crosshair on the shop text and on requisition's YES box, and the ammo panel covered requisition's "CLOSE (Esc / U)". The reticle, weapon / vehicle-weapon panel and health bar are now not painted while the shop or requisition is open.
2. SHOP: the field shop sells kit only and never said where craft come from. It now has the line "VEHICLES AND CRAFT: press U for requisition" (live key).
3. KEYS: the [H] controls line now ends "B shop · U vehicles" (live keys), and the test range's "Targets 0" is dropped.
4. FPS: the desfps readout (PLAY.bat sets REACH_DESFPS_V66=on) was printed over "MERIDIAN ARMED DEFENSE". It moves to 12, 72 (data fps_pos). J10 perfmon adds lines under it; the hunks don't touch each other.

Listed, NOT changed (looks / prices / design are Costa calls, or PC check):
5. The first minute is a 15.4 km Drawbridge drop-in flight to Anvil. The hint names keys, but there's no skip and no on-foot start. Design call.
6. The squad leader marker is a bare white "V" letter (squad_v58 marker text "V") with no legend. Suggest a chevron glyph or "SQUAD". Look call.
7. Two fire-team buys: the shop's fireteam is 1200 (four marines that follow) and the requisition's MARINE FIRE TEAM is 200. The name also differs (text MARINE, drawn TROOPER via names). Price/name call.
8. The drop-in pilot notice "Drawbridge pilot · LMB: roof missiles ..." still showed in the on-foot controls box 15 s later. It is a 3.5 s message, so this is likely the cloud's 2-3 fps; check on the PC.
9. The requisition fire-team tile carries "STAND-IN PICTURE" (real data, PC too). The other tiles are blank only in the cloud (no png).
10. Seated after a buy, the vehicle HUD shows only "E EXIT"; drive keys only under H. Minor.
11. Esc menu "The world keeps running" is true (the SURVIVED clock runs). Death screen "KILLED / REDEPLOY IN 07 / Your squad is still alive · 12 m" reads fine.
12. 100000 starting points (demo setting), not changed.

## Where it is (CRV17C/QUEUE_NEXT/M4_FIRSTTIME/)
- firsthelp_on_v7c_i4_j8.diff (518dc26a..39597770; base = v7c + I4 + J8), PLAY_SAFE_11273cdc_v7c_i4_j8_m4.bat (+1 line after SURVCAPDATA), PC_ROW_FIRSTHELP.bat
- FIRSTHELP_now_vs_new.jpg (shop, requisition, H: now vs new), stills_walk/ (whole walk, before), stills_after/ (switch on), logs/, SHA256.txt

## Checks run
- Gauge tests/v70firsthelp/run.sh GREEN. FH1 MENU, FH2 KEYS, FH3 SHOP and FH4 FPS pass, plus FH5 PAINT: a real hudimp paint gives 1 reticle and a weapon panel with menus shut, and 0 and none with requisition open.
- Red `-- off` fails all 5 rows.
- In game (walk_req_after.log): "M4HUD shop reticles 0 weapon_panel false", "closed reticles 1 weapon_panel true", "req reticles 0 weapon_panel false".
- Gates GREEN: swreg, dupkeys, playsafe 259, hdr, u5scan, growscan, gaugecov, comdrift, flagdoc, exledger, deadcode, rmflag. one_damage shows only the pre-existing bastion/aa.gd:242.
- Cloud noise: terrain_view.gd:94 get_width null (no terrain png in the cloud rig).

## Ready to fold in on the PC?
Apply the diff after J8, then use the bat. PC row: PC_ROW_FIRSTHELP.bat (headless gauge + a windowed walk, check 4 things by eye).

## Questions (for Costa, via M2-style list)
Items 5, 6 and 7 above.
