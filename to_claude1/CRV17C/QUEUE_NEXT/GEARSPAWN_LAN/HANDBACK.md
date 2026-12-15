# GEARSPAWN_LAN: gearspawn_v70 on a real-ENet LAN pair — holds; no fix needed. Test-only diff.
Done 02:44Z 15 Dec, cloud. Tree = 11273cdc + v6 + v7a + LANCE_FIX/gearspawn_on_v7a.diff (unchanged).

## Pair gauge tests/v70gearspawn/gs_pair.sh <label> <port> [KEY=VAL] (host + headless joiner, 127.0.0.1, SURVIVAL_JOIN.bat env)
The host puts a box on all 6 air pads; the JOINER buys a Lance (sabre) through req.request (the LANVEH path, host decides).
ON (logs/gsp_on_rows.txt), rc 0:
- GSP-BUY PASS: host delivered; joiner seated in REQ_sabre_1, 0.1 m up, lowest gear 0.30 m over the floor, PARKED, gear clip 1.00.
- GSP-COST PASS: price 3000; joiner points 100000 -> 97000, host book for net:<peer> 100000 -> 97000 (charged once on each side).
- GSP-SYNC PASS: host craft 0.00 m / 0.0 deg from the joiner's copy; host seat table names the joiner as driver.
- GSP-ROLL PASS: joiner W 4 s then S to a stop: rolled 298 m on the ground, host copy stopped 0.0 m from the joiner's.
RED REACH_GEARSPAWN_V70=off on both, rc 1 (logs/gsp_off_rows.txt): GSP-BUY FAIL (host refused "No free pad: ... all 2 air_l pads are taken", the old behaviour); GSP-COST PASS with 0/0 (the reservation came back); GSP-SYNC FAIL (no craft).

## Host authority
The ground spot is picked on the host only (padspawn.alt_pad -> gearspawn.ground_pad, with the joiner's body as asker); the joiner never runs alt_pad (lanveh.joiner_buy returns before it) and makes its copy at the host's transform. The charge is the host's reqpoints spend plus the joiner's reserve/settle, the same as a normal pad buy.

## Files
- gearspawn_lanpair_gauge_on_gearspawn.diff (sha fe36450e..., 2 new test files, no game code). Applies on top of gearspawn_on_v7a.diff.
- Harness note: the S key action is "back" (not "backward").

## PC rows owed
- Laptop joiner + PC host LAN: joiner buys a Lance with both air pads taken on the real ground: wheels down, roll and take off; host sees it follow. (Real ground may have no clear lane: then a GEARSPAWN "no level free spot" line and the buy is refused for a joiner, as before.)
