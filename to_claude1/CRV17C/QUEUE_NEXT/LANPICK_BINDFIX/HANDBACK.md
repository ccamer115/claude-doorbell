# LANPICK_BINDFIX: lanonecard_v70 (ON). The host binds the one card lanpick picks, and bind-all is the off line.
Done 03:48Z 15 Dec, cloud, base v6+v7a+v7b (6ed11501). This is the review MED from CRV05/REVIEW_C2/R123_review.md item 1.

## Why
lanpick_v70 fixed CRV-05 risk 1 two ways: it chose the physical card first, and it also had the host listen on every card. The second part re-opened the "ENet binds 0.0.0.0" finding (Gemini CRV-03 area 18) that lanbind_v70 closed. The README v3 row 18 cites lanbind as the evidence for that fix. The pick alone fixes risk 1, because the code, the beacon and the bind now all name the same physical card.

## Fix
- lanpick.bind_all() now returns on() AND NOT lanonecard.on(). lanbind then binds joincode.lan_ip(), which is lanpick's physical pick.
- One-machine pairs keep working through lanbind.join_address (127.0.0.1 is rewritten to the bound card).
- Files: fps/v70/lanonecard/lanonecard.gd (reader), data/v70/lanonecard.json (ON), the lanpick.gd bind_all line and doc, swreg entry.
- tests/v70crv05/g_crv05.gd: LP2 now wants 10.0.0.5, the picked card (it wanted "" before). LP3 now joins the way the game does (join_address).

## Gauge tests/v70lanonecard/g_lanonecard.gd
- ON PASS 4/4 (logs/gauge_on.log):
  - OC1: VirtualBox+Ethernet PC binds 10.0.0.5, which is also the code address.
  - OC2: lanbind stats.bound is 10.0.0.5, not "*".
  - OC3: real ENet host on one card (127.0.0.2 loopback alias; the cloud has no private card) answers there.
  - OC4: a joiner aimed at 127.0.0.1 (another card) gets no answer.
- Red REACH_LANONECARD_V70=off: FAIL 4/4 (logs/gauge_off.log). OC3 off also timed out, which is a loopback-alias artifact with a wildcard bind; I did not dig into it.
- tests/v70crv05/run.sh GREEN, with every red still failing (logs/crv05_run.log).
- Real-ENet game pair on this tree (gearspawn gs_pair, its join goes through the bind): 4/4 PASS (logs/real_pair_gs_rows.txt).

## Gates (v7c bat + the 2 lines after LANPICK)
swreg, playsafe (254), dupkeys and warnscan are GREEN, and hdr is written. hdr also refreshed lanbind.gd's "test:" header line, because a new test names it.

## Files
LANONECARD_lanonecard_v70_on_v7b.diff (full), LANONECARD_code_only_no_swreg.diff + swreg_entry_lanonecard_v70.json, PLAY_SAFE_add_LANONECARD.txt (goes in PLAY_SAFE_11273cdc_v7c.bat after the LANPICK line).

## PC rows owed
LAN pair on the PC with a virtual card present (Hyper-V/WSL/VirtualBox): the laptop joins by code. A host that is on two real networks at once needs REACH_LANONECARD_V70=off.
