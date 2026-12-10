"""ADD3 R4B NOZZLE (edges lane, 10 Dec 2026): shottri.gd picks pelican77_r4b_shot_v68.json for the R4b; probes read the chosen file. Fiction: a video game."""
import sys, os
S = sys.argv[1]
def rw(rel, pairs):
    p = os.path.join(S, rel); b = open(p, 'rb').read(); crlf = b'\r\n' in b; t = b.decode('utf-8').replace('\r\n', '\n')
    for old, new in pairs:
        assert t.count(old) == 1, (rel, old[:60], t.count(old)); t = t.replace(old, new)
    if crlf: t = t.replace('\n', '\r\n')
    open(p, 'wb').write(t.encode('utf-8'))
ST = 'fps/v68/shottri/shottri.gd'
rw(ST, [
('''	"data": "res://data/v68/shottri/shottri_pelican_v68.json", "env": "REACH_SHOTTRI_PELICAN_V68", "parts": 40}   # ADD3
''',
'''	"data": "res://data/v68/shottri/shottri_pelican_v68.json", "env": "REACH_SHOTTRI_PELICAN_V68", "parts": 40}   # ADD3
## ADD3 R4B NOZZLE (edges lane, 10 Dec 2026): the FFX02 Drawbridge R4b's MODE_TO_FLIGHT clip also turns PIVOT_NOZZLE_WING_L / _R (102 deg flight ->
## hover; on the R4 they are fixed to the wing). Its shot body = the same builder on the R4b glb (949591da: the R4's 97,239 triangles at the same rest),
## with those two nodes as groups of their own (46 groups, 215 shapes): the nozzle hulls and triangles turn with the drawn nozzles. Picked when the
## craft wears the R4b (tuning ffx02_model_v66 + a drawbridge_r4b model, as fps/v66/ffx02/bind.gd row_over sets it); the 44-group file otherwise.
## Lab red REACH_SHOTTRI_CONTROL=r4bold: the 44-group file on the R4b too (the db31 fail).
const PELICAN_R4B_MESH := "res://data/v68/shottri/pelican77_r4b_shot_v68.json"
'''),
('''## ADD3: the D77 Pelican. The guard as the E2's (the 40 collision parts, point count + bounds within 2 mm), and every group node in the model.
static func _build_pelican(craft):
	return _build_follow(craft, PELICAN)
''',
'''## ADD3: the D77 Pelican. The guard as the E2's (the 40 collision parts, point count + bounds within 2 mm), and every group node in the model.
static func _build_pelican(craft):
	return _build_follow(craft, pelican_cfg(craft))


## ADD3 R4B NOZZLE: this craft wears the FFX02 Drawbridge R4b (its swivelling wing nozzles)
static func is_r4b(craft) -> bool:
	if craft == null or not is_instance_valid(craft):
		return false
	var t = craft.get("tuning")
	return t is Dictionary and bool((t as Dictionary).get("ffx02_model_v66", false)) and String((t as Dictionary).get("model", "")).get_file().begins_with("drawbridge_r4b")


## ADD3 R4B NOZZLE: the PELICAN row with the shot data for this craft's model (the R4b file when it wears the R4b and the file is there)
static func pelican_cfg(craft) -> Dictionary:
	if is_r4b(craft) and control() != "r4bold" and FileAccess.file_exists(PELICAN_R4B_MESH):
		var c := PELICAN.duplicate()
		c["mesh"] = PELICAN_R4B_MESH
		return c
	return PELICAN


## ADD3 R4B NOZZLE: the shot data file this craft's body is (or would be) built from (probes read the same file)
static func pelican_mesh(craft) -> String:
	return String(pelican_cfg(craft).mesh)
'''),
])
PR = 'tests/v68/shottri/probe_shottri_d77.gd'
p = os.path.join(S, PR); t = open(p, 'rb').read().decode()
n = t.count('ST.PELICAN.mesh'); assert n == 4, n
t = t.replace('String(ST.PELICAN.mesh)', 'ST.pelican_mesh(craft)').replace('ST.PELICAN.mesh', 'ST.pelican_mesh(craft)')
old = 'say("SETUP: ramp deploy %.4f deg'
assert t.count(old) == 1
t = t.replace(old, 'say("SETUP: shot data %s (R4b %s)" % [ST.pelican_mesh(craft), str(ST.is_r4b(craft))])   # ADD3 R4B NOZZLE\r\n\t' + old if '\r\n' in t else 'say("SETUP: shot data %s (R4b %s)" % [ST.pelican_mesh(craft), str(ST.is_r4b(craft))])   # ADD3 R4B NOZZLE\n\t' + old)
open(p, 'wb').write(t.encode())
RB = 'tests/v68/r4bcheck/probe_r4b_on.gd'
rw(RB, [
('''	# NODES44
	var miss: Array = []; var off: Array = []; var worst := 0.0; var rows := 0
	for ln in FileAccess.get_file_as_string("res://data/v68/r4bcheck/D77_GROUP_NODES.txt").split("\\n"):''',
'''	# NODES44 (ADD3 R4B NOZZLE: NODES46 when the R4b shot data is in the tree: the 44 + PIVOT_NOZZLE_WING_L / _R, list D77_R4B_GROUP_NODES.txt)
	var miss: Array = []; var off: Array = []; var worst := 0.0; var rows := 0
	var r4bl := "res://data/v68/r4bcheck/D77_R4B_GROUP_NODES.txt"
	var use46 := FileAccess.file_exists("res://data/v68/shottri/pelican77_r4b_shot_v68.json") and FileAccess.file_exists(r4bl)
	var want_rows := 46 if use46 else 44
	for ln in FileAccess.get_file_as_string(r4bl if use46 else "res://data/v68/r4bcheck/D77_GROUP_NODES.txt").split("\\n"):'''),
('''	ok("NODES44", rows == 44 and miss.is_empty()''', '''	ok("NODES%d" % want_rows, rows == want_rows and miss.is_empty()'''),
])
print('patched', ST, PR, RB)
