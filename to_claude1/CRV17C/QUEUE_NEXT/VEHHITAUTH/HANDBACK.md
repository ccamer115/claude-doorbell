# VEHHITAUTH: vehhitauth_v70 ON (LAN joiner vehicle hit claims checked against the host's seat record)
Base: PC main 40c89b29. Cloud, 15 Dec ~08:40Z. Finding: P1 RESCORE_40c89b29.md area 18 "T_VHIT vehicle hit claims check neither seat nor weapon class (vehnet.gd:1507-1564)".

## What changed
- vehnet._host_hit now asks vehhitauth.judge() after its own checks and before the vhitbudget bucket.
  - On foot (no seat in vehnet drive/seats/riders, no recent seat via airclaim, no survnet base gun): cap = the largest hand weapon round in the data (arms.json damage + player_rifle_default = 16 today), label forced to "Rifle".
  - Any seat (driver, gunner, door/passenger row, base gun): cap = seat_raw_max 90 (data scan: the Gauss Warthog vehicle_raw 90 is the biggest single vehicle-seat round; craft guns 7-30, rotary 10-20, chaingun 14).
  - A round on the vehicle the joiner sits in (live seat) is refused ("own vehicle"). Vehicle guns already exclude their own body from the ray, so legit play never sends this.
  - Over the cap = clamped, not refused (a lagged seat change must not eat real damage).
- Off (REACH_VEHHITAUTH_V70=off): exactly the old rule (min(raw, 200), the joiner's label).
- Not done: per-gun caps for each vehicle (one cap for all seats). Shells and salvos go through T_VBOOM, which this does not touch.

## Files (diff VEHHITAUTH_on_40c89b29.diff, sha a540a43a, 8 files; .uid excluded)
fps/v70/vehhitauth/vehhitauth.gd, data/v70/vehhitauth.json, fps/v67/vehnet/vehnet.gd (+7 lines), tests/v70vehhitauth/{g_vehhitauth.gd,run.sh}, data/v70/swreg.json + docs/v70_switches.md (register/doc), tests/v70netauth2/g_netauth2.gd (NA6 pins the switch off with override: its joiner drives vehicle 0 and shoots vehicle 0, so the seat check refused every claim; the row tests the raw bucket alone).
On the v7d stack: vehnet.gd applies cleanly; swreg.json/docs conflict (generated): re-register with
`python3 reg.py vehhitauth_v70 Claude2 tests/v70vehhitauth/run.sh "fps/v67/vehnet/vehnet.gd:1566 | var vpay ... vhit_pay(" fps/v70/vehhitauth/vehhitauth.gd,fps/v67/vehnet/vehnet.gd,data/v70/vehhitauth.json` then swdoc write.
PLAY_SAFE: `set "REACH_VEHHITAUTH_V70=off"` after SKINJOB in PLAY_SAFE_40c89b29_v7d_vehhitauth.bat (sha 3c5abd7c, CRLF).

## Checks (measured)
- Gauge tests/v70vehhitauth/run.sh (real vehnet._host_hit + real VehDmg.player_round): ON 9/9 rows OK; red (env off) fails 4 (FOOT_200 paid 200, FOOT_LABEL "Scorpion", SEAT_200 paid 200, OWN_VEH paid 50). GAUGE GREEN.
- tests/v70netpair/run_all.sh: first run RED on U3 netauth2 NA6 only (the own-vehicle case above); after the gauge pin, netauth2 GREEN (12 reds bite). All other netpair rows ok.
- Other VHIT gauges with the switch on vs off: joinhit, splashhit, headclaim identical/green; rg5_10a and g_ff3m fail the same way ON and OFF (cloud rig, known).
- Quick gates on 40c89b29 + this: hdr, swreg, swdoc, u5scan, growscan, deadcode GREEN; gaugecov 2 rows and batdead RED are the same as the base (stack bat on main).
