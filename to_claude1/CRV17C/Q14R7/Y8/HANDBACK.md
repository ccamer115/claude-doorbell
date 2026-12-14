---
id: REFILL 9 Y8 (comment drift: "default OFF" on switches that ship ON)
from: Claude2 (cloud thread "Turn on the next 15 switched-off rows")
status: DONE
machine: cloud
base: PC main e7219965 (cloud tree = cdd5b0f4 + MAIN_cdd5b0f4_to_e7219965.diff.gz, sha 2d9865d3 checked)
---
# Y8: 75 drift rows on e7219965 -> 0. 35 comments called an ON switch OFF by default, and 40 swreg "default" values said false for switches the data ships ON. All fixed, with a new gate tools/v70/comdrift/comdrift.py and a planted red.

## Gate: python3 -I tools/v70/comdrift/comdrift.py [<tree>] [--list] [--reverse]
- Switches = every bool in a data/**/*.json "flags" table (974; *.bak and register files skipped; mixed copies skipped).
- OFFCLAIM: a .gd comment (client/ fps/ sim/) or a data-json "_..." text says default OFF / OFF by default / ships OFF / file default OFF for a switch named earlier in the same sentence (json text: only its own flags, or the file's single flag), while the data ships it ON.
  Not counted: the loader fallback ("default OFF when the file or the flag is missing", "without the file"), quotes of Costa's rule ("nothing ships OFF"), and texts that later say it ships ON.
- SWREGDEF: data/v70/swreg.json default differs from the data value.
- Exit 0 only with 0 rows. 0 switches found = FAIL (nothing judged). Opt-out `COMDRIFT-OK: <why>` (used once: fleetinfo "Always show health bars" = the Settings box starts unticked, the switch is ON).
- Reds: tools/v70/comdrift/red/ (planted tree) FAIL 2 (OFFCLAIM 1, SWREGDEF 1; its fallback line and rule quote are not counted). Second red: e7219965 before this diff FAIL 75 (comdrift_before_e7219965.txt).

## Fixed (Y8_comdrift_on_e7219965.diff, 35 files, comments/text + swreg defaults only, no code or flag value change)
- 30 .gd/json texts reworded to "data default ON" / "data ships ON" (off-arm descriptions kept, e.g. "data default ON; off = the tree before J-102"): stream_v54, unstickexc, alarmone, requisition, deathclips, anvil_layout, pelsite wreck95/open95/rear95, enginedmg, ramfeel, legrest, tankreport, crashobj, dropin+basedrop, flightdmg, rider77, settleveh, airbal (gd+json), edgecaps, farshell, firetime, rotorspool, vehsmoke, flyin, hexgrid, killfeednet, cis_pd_v54, wfxshare+wfxwarm, sqarrive+boltorphan, ringstrip.
- 40 swreg defaults false -> true (aaridge, aggro_air, badger_r9, bfinvert, bfland_terrain, bframpfit, boltspeed x2, crashbake, desert ... full list in comdrift_before_e7219965.txt SWREGDEF rows). swreg check GREEN after.
- Other gates on the fixed tree: flagdoc GREEN, rmflag PASS. swdoc check is RED on e7219965 before and after (docs/v70_switches.md stale already; it needs the PC PLAY_SAFE.bat to rewrite) -> rerun `swdoc.py write --playsafe <bat>` on the PC after this lands (the register column changes for those 40).
- Report only (not drift, comment says ON, data OFF on purpose): buyold_v70 (inverted switch), pathfix_v64, rockvar_v70 (held for PC rows).
PLAY_SAFE: none (no switch value changes).
