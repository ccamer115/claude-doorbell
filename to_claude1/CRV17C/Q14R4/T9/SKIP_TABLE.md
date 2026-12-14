| file:line | kind | counted | reason (printed text after SKIP) |
|---|---|---|---|
| tests/golden/s3/t_simple.gd:47 | whole run | yes | "no %s in the desert game" % want) |
| tests/golden/s3/t_simple.gd:55 | whole run | yes | "not seated") |
| tests/v59/test_npcdoors.gd:514 | whole run | yes | 0 checks judged (feel arm %s, %d runs)" % [arm, runs.size()]) # Q14R4 T9: a run that judged nothing says SKIP  |
| tests/v59/test_npcseats.gd:503 | per row | yes | REFUSED (b) skipped: the guard point cannot be within 6 m of the plasma chair (%.1f m) and over 12 m from the  |
| tests/v59/test_npcseats.gd:603 | per row | yes | not judged) |
| tests/v66gl/probe_gl.gd:780 | per row | yes | walk set off)") |
| tests/v66gl/probe_gl.gd:888 | per row | yes | no walk set)") |
| tests/v66gl/probe_gl.gd:916 | per row | yes | gate %s)" % BF.walk_gate()) |
| tests/v66gl/probe_gl.gd:1066 | per row | yes | not judged) |
| tests/v66l2/probe_l2.gd:233 | per row | yes | no %s on this map)" % [id.to_upper(), id]) |
| tests/v66l2/probe_l2.gd:574 | per row | yes | not judged) |
| tests/v66rf/probe_rf.gd:145 | per row | yes | no throw)") |
| tests/v66rf/probe_rf.gd:170 | per row | yes | not judged) |
| tests/v66tr/probe_tr.gd:139 | per row | yes | the Scorpion has no separate coax sound)") |
| tests/v66tr/probe_tr.gd:175 | per row | yes | not judged) |
| tests/v67s4_noise/compare_noise.py:21 | per row | NO | not PASS). |
| tests/v68/oldmodel/oldmodel_v68_probe.gd:58 | per row | yes | -24s %s not in this tree (not folded here)" % [k, OPTIONAL[k]]) |
| tests/v68/oldmodel/oldmodel_v68_probe.gd:97 | per row | yes | not judged) |
| tests/v68elevup/elevup_clip.gd:69 | per row | yes | no %s/%s" % [actor, g.turret, g.barrel]) |
| tests/v68elevup/elevup_clip.gd:144 | per row | yes | not judged) |
| tests/v68elevup/elevup_gauge.gd:191 | per row | yes | no aim_v58") |
| tests/v68elevup/elevup_gauge.gd:195 | per row | yes | not judged) |
| tests/v68pelmerge/unit_pelmerge_hull.gd:177 | per row | yes | s: the hull row's left engine names no node of this model (pre-existing: the unmerged D77 has none either)" %  |
| tests/v68pelmerge/unit_pelmerge_hull.gd:210 | per row | yes | not judged) |
| tests/v69boost/boost.gd:92 | whole run | yes | craft '%s' has no boost row" % [arm.to_upper(), craft_name, craft_id]) |
| tests/v69boost/boost.gd:264 | whole run | yes | craft '%s' has no FLIGHT mode in this tree (HOVER only): its boost row waits for one" % [arm.to_upper(), craft |
| tests/v69boost/boost.gd:379 | whole run | yes | this craft has no height fade rows in stallflight.json" % craft_name) |
| tests/v69rolltakeoff/ri_rolltakeoff.gd:723 | per row | NO | s%s" % [row.to_upper(), rtk_craft_arg, why, (" control=" + control) if control != "" else ""]) |
| tests/v69rolltakeoff/rolltakeoff.gd:180 | whole run | yes | craft '%s' has no tuning row in this tree" % [arm.to_upper(), craft_name, craft_id]) |
| tests/v69stallflight/stallflight.gd:140 | whole run | yes | craft '%s' has no tuning row in this tree (rows: %s)" % [arm.to_upper(), craft_id, ", ".join(tun.keys())]) |
| tests/v69stallflight/stallflight.gd:267 | whole run | yes | this craft has no fast-flight (plane) mode in this tree: stall flight does not apply to it" % [arm.to_upper(), |
| tests/v70deathsnd/probe_deathsnd.gd:238 | per row | yes | no craft seat; %d craft)" % [row, all.size()]) |
| tests/v70deathsnd/probe_deathsnd.gd:300 | whole run | yes | not run in QUICK)" % ["PASS" if fails == 0 else "FAIL", fails]) # Q14R4 T9: QUICK says what it skipped and exi |
| tests/v70deathsnd/probe_deathsnd.gd:375 | per row | yes | no cov soldier in the director)") |
| tests/v70deathsnd/probe_deathsnd.gd:405 | per row | yes | could not seat; mode %s)" % String(game.possession.mode)) |
| tests/v70deathsnd/probe_deathsnd.gd:411 | per row | yes | not judged) |
| tests/v70gearlow/probe_gearlow.gd:262 | whole run | yes | gauge not judged (GEARLOW_ONLYCRASH readout: 3 crash rows, 0 gauge rows)") # Q14R4 T9: a readout mode says SKI |
| tests/v70hawkfix/probe_hawkfix.gd:212 | per row | yes | the craft did not survive the wedge row" + ("" if HF.on() else " (off: expected)")) |
| tests/v70hawkfix/probe_hawkfix.gd:240 | per row | yes | not judged) |
| tests/v70holdwalk/hold_pair.gd:109 | per row | yes | str(holding), str(held), str(jb.global_position.round()) if jb != null else "-"]) |
| tests/v70holdwalk/hold_pair.gd:125 | per row | yes |  txt]) |
| tests/v70holdwalk/hold_pair.gd:148 | per row | yes |  t2]) |
| tests/v70holdwalk/hold_pair.gd:175 | per row | yes | not judged) |
| tests/v70poseskip/poseskip.gd:136 | per row | yes | SKIP: %d of 600 poses skipped (%.0f%%, want >= 40%%) = %d joint writes saved -> %s" % [skipped, 100.0 * skippe |
| tests/v70poseskip/poseskip.gd:151 | whole run | yes | RESULT %s" % ("PASS" if ok else "FAIL" + ("" if exact_ok else " EXACT") + ("" if skip_ok else " SKIP"))) |
| tests/v70ringcover/ri_ringcover.gd:44 | per row | yes | data/v70/ringcover/ not baked yet (PC: merge, bake_nav, stamp)") |
| tests/v70ringcover/ri_ringcover.gd:122 | per row | yes | not judged) |
| tests/v70rockcell/ri_rockcell.gd:45 | whole run | yes | headless: no renderer)"); quit(0); return |

SKIPTABLE 48 SKIP sites in 23 files; uncounted per-row sites 2
