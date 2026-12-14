import json, re, os, sys, subprocess
sys.argv = ["x", "-a"]
D = "/tmp/u6/gr"
exec(open("/root/u6tools/score.py").read().split("for r in rows:")[0])
NOTE = {
 "aigren_v70": ("CLOUD-ART", "all 5 behaviour rows PASS; FAIL only on the ERRORS row (12 engine errors = missing grenade_plasma.glb import)"),
 "airbrake_v70": ("CLOUD-ART", "rerun --arm=brake: ON and off give the same 157.8/116.2 m/s, so the brake never acts on the cloud Drawbridge stand-in (C12 art missing). PC row owed"),
 "flyinstay_v70": ("ARGS", "test_g19fix.gd needs --arm=<arm>; PC/laptop row owed"),
 "flyinfar_v70": ("ARGS", "probe_bodies.gd prints no verdict line (diagnostic); real gauge test_g19fix --arm owed"),
 "dbstall50_v70": ("CLOUD-ART", "rerun --arm=slowlevel --control=stall50 / stall50red: both SKIP, the cloud Drawbridge (dropship) has no plane mode in this tree (C12 art). PC row owed"),
 "lancerow_v70": ("ARGS", "stallflight.gd needs --arm; not rerun in time"),
 "flyhitch_v70": ("ARGS", "ri_flyin needs a row name"),
 "jetkeep_v70": ("ARGS", "veltrace gauge needs REACH_VELTRACE=1"),
 "bastionaa_v70": ("CLOUD-ART", "no Bastion (Mammoth GB3 glbs not in this cloud tree)"),
 "bastiondrive_v70": ("CLOUD-ART", "no Bastion (Mammoth GB3 glbs)"),
 "bastionnav_v70": ("CLOUD-ART", "no Bastion (Mammoth GB3 glbs)"),
 "beetlewalk_v70": ("CLOUD-ART", "rig incomplete (Titan Beetle art)"),
 "chingunner_v70": ("CLOUD-ART", "Pelican/D77 chin gun art"),
 "drbc12aft_v70": ("CLOUD-ART", "no C12 model (ADD3 art)"), "drbc12gear_v70": ("CLOUD-ART", "no C12 model"), "drbc12onepane_v70": ("CLOUD-ART", "no C12 model"),
 "drbc12pit_v70": ("CLOUD-ART", "no C12 model"), "drbc12turret_v70": ("CLOUD-ART", "no C12 model"),
 "edgecapsbuilt_v70": ("CLOUD-ART", "firebase building glbs missing (47 refusals)"),
 "trebfan_v70": ("CLOUD-ART", "Trebuchet E2 scene has no FAN_ROTOR nodes in cloud (art)"),
 "tortfix_v70": ("CLOUD-ART", "Tortoise needs its VDMG collision glb"),
 "padspawn_v70": ("CLOUD-ART", "PS-GROUND: Badger (Cobra) art missing, spawns at origin (known cloud trap)"),
 "packsign_v70": ("CLOUD-ART", "no raw_bundle.pck in cloud (friend pack is a PC/laptop build)"),
 "friendpack_v70": ("CLOUD-ART", "no raw_bundle.pck in cloud"),
 "fps3drec_v70": ("CLOUD-ART", "renders/recording rows need a display + art"),
 "poolwarm_v70": ("OFF IN DATA", "data/v70/crv17b_c2.json has poolwarm_v70 false on the stack: the gauge runs with the switch off. NO-OFF rule: needs ON or a written reason"),
 "holdwalk_v70": ("PAIR", "two-process LAN gauge (run.sh), single run says net off"),
 "respawnsync_v70": ("PAIR", "two-process LAN gauge, single run says net off"),
 "remotewatch_v70": ("CLOUD-RIG", "joiner lands at y -50 (cloud flat stand-in ground); laptop/PC row owed"),
 "walkinlan_v70": ("CLOUD-ART", "'Not on the menu: bastion' (Bastion art missing so it is not buyable in cloud)"),
 "survadmit_v70": ("CLOUD-RIG", "AIRHOLD launched false / RUN peak 140: dropship + nav bins in cloud; PC row owed"),
 "loadgate_v70": ("TIMING", "cap/stall rows are wall-clock; failed twice with 4-5 gauges in parallel on 4 cores (EARLY stalled 1.0 s at 2.5 s). Needs a quiet machine: PC/laptop row owed"),
 "stormwarm_v70": ("TIMING", "frame-time probe: one 53.5 ms frame after the strike with 5 gauges in parallel; red also PASS so the probe cannot tell under load. Quiet-machine row owed"),
 "rockvar_v70": ("CLOUD-RIG", "rock rows need the PC TIMING_TERRAIN row (stays with PC)"),
 "ringstrip_v70": ("CLOUD-RIG", "moved 0/744: ringstrip moves rocks only through the bake (J-27 note); cloud has no ring bake"),
 "vstate_v70": ("CLOUD-RIG", "ri_vsync aborts rc -6 (native .so built on v3, not this stack); PC row owed"),
 "vsync8_v70": ("CLOUD-RIG", "same ri_vsync abort rc -6"),
 "perid_v70": ("FIXED", "gauge planted hawk stall 61 but stallpair_v70 (Costa 13:35Z, Ballista stall 40) replaced it -> FAIL. Fix 3 pins stallpair off inside this gauge only: PASS 0 bad, red REACH_PERID_V70=off FAIL 5 bad"),
 "seatrole_v70": ("REAL FAIL", "A1 'lone Warthog DRIVER claims the pod' paid heavy, want small (also fails ff1fix/seatgun rows: same gauge). airclaim.heavy_gun gives the driver a heavy gun on the stack; ff1fix rocket_driver is off when seatrole is on, so the source is elsewhere (salvo/hog row). Sent to the stack thread for the seatrole/airclaim owner"),
 "seatgun_v70": ("REAL FAIL", "same gauge and row as seatrole A1"),
 "ff1fix_v70": ("REAL FAIL", "same gauge and row as seatrole A1"),
 "scrapecrash_v70": ("CLOUD-ART", "run_scrape.sh flight film rig; PC/laptop row"),
 "nocapaim_v70": ("RED INERT", "red REACH_NOCAPAIM_V70=off still PASS: desert_nospirit_v70 removed the Spirit, so no cap_ target exists to aim at. Gauge red needs nospirit off too"),
 "salvobank_v70": ("ARGS", "runner picked g_salvoclaim.gd (salvoclaim's red: REACH_SALVOCLAIM_V70=off FAIL 4 bad, verified); salvobank's own red not identified in time"),
 "stalltp_v70": ("ARGS", "runner picked probe_hawkfix (its red is REACH_HAWKFIX_V70); stalltp red is in stallflight --arm, not rerun"),
 "seatbool_v70": ("OK (rerun)", "red REACH_SEATBOOL_V70=off with want=on: FAIL rows=8 (verified)"),
 "wreckdig_v70": ("OK (rerun)", "red REACH_WRECKDIG_V70=off with --want=on: FAIL switch off (verified)"),
 "shellair_v70": ("OK (rerun)", "red REACH_SHELLAIR_CONTROL=nocraft: FAIL gate_on (verified)"),
 "hovercamlock_v70": ("ON ONLY", "run.sh, ON PASS; red arm not driven by the runner"),
 "buyold_v70": ("ALLOW", "OFF inverted, deletion after tonight (Costa ruling 4)"),
 "lightcap_v70": ("NO GAUGE IN v1", "gauge_moth rows; reds measured in RED R8 (cloud lab), not rerun"),
 "zkeepsink_v70": ("NO GAUGE IN v1", "gauge_moth rows; reds measured in RED R8, not rerun"),
 "ff3mfix_v70": ("NOT RUN", "g_ff3m.gd arm on/fix: runner had no gauge (covmap missed it before fix 2)"),
 "rockcell_v70": ("OK (rerun)", "render gauge: lavapipe + xvfb-run, vulkan: ON PASS (shadow 1221 vs 1229 px), red REACH_ROCKCELL_CONTROL=lightcam FAIL RC-4 (0 px)"),
 "approvedsnd_v70": ("CLOUD-ART", "9-min rerun: CUT 0, GENERATED 0, plays 0: the sound files are gitignored and not in the cloud tree. PC row owed"),
 "hitfill_v70": ("CLOUD-RIG", "test_covkit watchdog: tools/soldier_kit/rig_check.py missing in this tree. PC row owed"),
 "hawkfloat_v70": ("ON ONLY", "ON PASS; red run passed 9 min without ending (rerun still running at hand-back)"),
 "stamptri_v70": ("OK (new)", "tests/v70stamptri/g_stamptri.gd (fix 2): ON PASS 4/4, red FAIL"),
}
EE1 = {"blastbudget_v70","chatrate_v70","drivepace_v70","hitbudget_v70","inputflood_v70","renamelock_v70","smallbudget_v70"}
out = []
cnt = {}
for sw, g, how, on, red in sorted(rows):
    if sw in NOTE: cls, note = NOTE[sw]
    elif sw in EE1 and on[0] == "PASS": cls, note = "OK", "ee1_gauge red mode prints PASS when attacks get through (EE1GAUGE PASS attacks_through=14 mode=red) = red bites"
    elif on[0] == "PASS" and red[0].startswith(("FAIL", "TIMEOUT")) and red[0] != "TIMEOUT": cls, note = "OK", ""
    elif on[0] == "TIMEOUT" or red[0] == "TIMEOUT": cls, note = "TIMEOUT", "no verdict in 2 min, and the 9-min rerun was still running at hand-back. Long row: PC/laptop owed"
    else: cls, note = "CHECK", on[1][:120]
    cnt[cls] = cnt.get(cls, 0) + 1
    out.append("| %s | %s | %s | %s | %s | %s |" % (sw, g or "-", on[0], red[0], cls, note.replace("|", "/")))
print(json.dumps(cnt))
open("/tmp/u6/table.md", "w").write("\n".join(out) + "\n")
open("/tmp/u6/cnt.json", "w").write(json.dumps(cnt))
