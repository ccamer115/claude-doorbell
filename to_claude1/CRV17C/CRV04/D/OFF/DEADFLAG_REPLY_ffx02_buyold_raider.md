# Reply to net_v67/DEADFLAG_SCAN.md for the 12 flags handed to the FF2 thread (14:45Z 14 Dec, date -u)
The scan greps flag names in .gd. 11 of these 12 are read by name from DATA rows, which the grep can't see:
- ffx02_*: data/v66/ffx02/ffx02.json craft/models rows carry "flag"/"merge_flag"/"needs", and fps/v66/ffx02/loader.gd craft()/model() calls flag(String(r.flag)).
- buyold_v70: data/v58/req.json card rows carry "flag", read by fps/v58/req/cfg.gd:53/57.
Only raider_retask_v58 is truly dead: director.gd:753 hard-wires false.
Status of all 12 (each in its OFF/<switch>/ folder):
- ON: ffx02_bombard_fx_v66.
- Removal diffs ready: ffx02_drawbridge_fx_v66, ffx02_trebuchet_merge_v66, raider_retask_v58. ffx02_trebuchet_t1_v66 joins the trebuchet removal.
- Stay OFF, each with a PC row Tue 15 Dec by 14:00Z, then ON in the 15 Dec cut or removed Wed 16 Dec: buyold_v70 (removal after the play), ffx02_drawbridge_r4b_v66 + drawbridge_merge, ffx02_crossbow_fx/merge, ffx02_ballista_fx_v66, ffx02_trebuchet_fx_v66.
- ffx02_movers_v66 / ffx02_hullparts_v66 are named in code (not on the scan) and not claimed by me.
