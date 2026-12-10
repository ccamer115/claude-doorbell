#!/usr/bin/env python3
"""V68 FIRETIME patcher (10 Dec 2026). Fiction: a video game. Needs FIRESND_V68 applied (fps/v68/firesnd/firesnd.gd present); works with or without FARSHELL_V68.
Costa (V68_2): the tank shot's barrel sound is a little late. The game starts it on the shell's own physics tick (cloud + PC gauge), so the one lever in the game is
the package boom's own quiet lead-in: fire.tres reaches its punch 11.1 ms in, far.tres 18.5 ms in. ON: your own tank's package fire cue starts past that lead-in.
Usage: python patch_firetime_v68.py <source_root> --check | --apply | --revert
Switch: firetime_v68 (data/v68/firesnd.json, default OFF; env REACH_FIRETIME_V68=on|off beats it). PLAY bat line: set "REACH_FIRETIME_V68=on"
"""
import json, os, shutil, sys

MARK = "V68 FIRETIME"
BAK = ".firetime_bak"
HOST = "fps/v65/vfx2/host.gd"
FS = "fps/v68/firesnd/firesnd.gd"
JS = "data/v68/firesnd.json"
HOST_A = ('\t\t\t\t\tp.volume_db += linear_to_db(maxf(g, 0.0001))\n\t\t\t\t\tstats["cues"] += 1)\n\treturn inst\n',
          '\t\t\t\t\tp.volume_db += linear_to_db(maxf(g, 0.0001))\n'
          '\t\t\t\t\tvar lead := FireSndV68.fire_lead_s(veh, id, _role)   # V68 FIRETIME (firetime_v68): your own tank\'s barrel boom starts past its quiet lead-in (off: 0)\n'
          '\t\t\t\t\tif lead > 0.0:\n\t\t\t\t\t\tp.seek(lead)\n'
          '\t\t\t\t\tstats["cues"] += 1)\n\treturn inst\n')
FS_ADD = '''

## V68 FIRETIME (firetime_v68, file default OFF, env REACH_FIRETIME_V68=on|off beats it). Costa 10 Dec (V68_2): "the tank shot is a little delayed; the sound from
## when it exits the barrel should match when it actually exits". Gauged (tests/v68firetime, cloud + PC 10 Dec): the barrel sounds start on the shell's own physics
## tick; the rest is Windows/Godot's audio pipeline (~10 ms driver + the mix cycle), which no game code shortens. The one lever in the game: the tank packages'
## boom has a quiet lead-in (fire.tres punches 11.1 ms in, far.tres 18.5 ms in). ON: your own tank's package fire cue starts at fire_lead_ms (seconds returned).
static var _ft := -1
static func fire_lead_s(veh: Node, id: String, role: String) -> float:
	if _ft < 0:
		var env := OS.get_environment("REACH_FIRETIME_V68").strip_edges().to_lower()
		if env in ["on", "1", "true"]:
			_ft = 1
		elif env in ["off", "0", "false"]:
			_ft = 0
		else:
			_ft = 1 if bool((_read().get("flags", {}) as Dictionary).get("firetime_v68", false)) else 0
	if _ft != 1 or not (role in ["fire", "far"]) or not own(veh):
		return 0.0
	var t: Dictionary = (_read().get("fire_lead_ms", {}) as Dictionary).get(id, {})
	var ms := float(t.get(role, 0.0))
	if ms > 0.0:
		stats["lead_trim"] = int(stats.get("lead_trim", 0)) + 1
	return ms / 1000.0
'''


def main():
    if len(sys.argv) < 3 or sys.argv[2] not in ("--check", "--apply", "--revert"):
        print(__doc__); sys.exit(2)
    root, mode = os.path.abspath(sys.argv[1]), sys.argv[2]
    P = lambda r: os.path.join(root, r)
    if mode == "--revert":
        for r in (HOST, FS, JS):
            if os.path.exists(P(r) + BAK):
                shutil.copy2(P(r) + BAK, P(r)); os.remove(P(r) + BAK); print("  restored " + r)
        print("FIRETIME REVERT: OK"); return
    bad = []
    if not os.path.exists(P(FS)):
        bad.append("FIRESND_V68 not applied (%s missing)" % FS)
    host = open(P(HOST), "rb").read().replace(b"\r\n", b"\n").decode() if os.path.exists(P(HOST)) else ""
    host_done = MARK in host
    if not host_done and host.count(HOST_A[0]) != 1:
        bad.append("%s: anchor found %d times" % (HOST, host.count(HOST_A[0])))
    if "FireSndV68" not in host:
        bad.append("%s has no FireSndV68 (firesnd not applied)" % HOST)
    if bad:
        for b in bad: print("  BAD " + b)
        print("FIRETIME %s: FAIL" % mode[2:].upper()); sys.exit(1)
    if mode == "--check":
        print("FIRETIME CHECK: OK (%s)" % ("already applied" if host_done else "3 files to edit")); return
    for r in (HOST, FS, JS):
        if not os.path.exists(P(r) + BAK):
            shutil.copy2(P(r), P(r) + BAK)
    if not host_done:
        raw = open(P(HOST), "rb").read(); crlf = b"\r\n" in raw
        txt = host.replace(HOST_A[0], HOST_A[1], 1)
        open(P(HOST), "wb").write((txt.replace("\n", "\r\n") if crlf else txt).encode())
    fs = open(P(FS), encoding="utf-8").read()
    if "fire_lead_s" not in fs:
        open(P(FS), "w", encoding="utf-8").write(fs.rstrip("\n") + "\n" + FS_ADD)
    d = json.load(open(P(JS), encoding="utf-8"))
    d.setdefault("flags", {})["firetime_v68"] = d.get("flags", {}).get("firetime_v68", False)
    d["fire_lead_ms"] = {"scorpion_cannon": {"fire": 10.0, "far": 17.0}, "grizzly_cannons": {"fire": 10.0, "far": 17.0}}
    d["_comment_firetime"] = "V68 FIRETIME (OFF by default; env REACH_FIRETIME_V68): your own tank's package boom starts past its quiet lead-in (fire.tres punch at 11.1 ms, far.tres 18.5 ms; trims 1 ms short of each)."
    json.dump(d, open(P(JS), "w", encoding="utf-8"), indent=1)
    print("FIRETIME APPLY: OK")


main()
