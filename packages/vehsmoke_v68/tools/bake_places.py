#!/usr/bin/env python3
"""V68 VEHSMOKE: merge a place bake into data/v68/vehsmoke.json. Fiction: a video game.
1) godot --headless --fixed-fps 60 --path <source> -s res://tests/v68vehsmoke/place_bake.gd > bake.log   (REACH_SURVIVAL_V67=off; VS_BAKE_ROWS=a,b,c for other rows)
2) python tools/bake_places.py bake.log <source>/data/v68/vehsmoke.json [--force row,row] [--table place_more]
v6: VS_BAKE_ROWS=more bakes the Amalgam ground vehicles and the option rows; merge those with --table place_more (the sub-switch's table; craft:* rows there are hand-written and kept).
Rows in KEEP were placed by hand and approved by Costa: never overwritten unless named in --force. A new vehicle = add its row id to VS_BAKE_ROWS and run both steps."""
import sys, json
KEEP = {"scorpion"}
log, path = sys.argv[1], sys.argv[2]
force = set(sys.argv[sys.argv.index("--force") + 1].split(",")) if "--force" in sys.argv else set()
table = sys.argv[sys.argv.index("--table") + 1] if "--table" in sys.argv else "place"
d = json.load(open(path)); place = d["values"].setdefault(table, {}); n = 0
for ln in open(log, errors="replace"):
    if not ln.startswith("PLACE "): continue
    for row, v in json.loads(ln[6:]).items():
        if row in KEEP and row not in force:
            print("kept (hand-placed):", row); continue
        v["_from"] = "place_bake"; place[row] = v; n += 1; print("baked:", row)
json.dump(d, open(path, "w"), indent=1); print("merged", n, "rows")
