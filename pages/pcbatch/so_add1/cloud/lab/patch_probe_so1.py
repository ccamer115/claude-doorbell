"""SHELLOPEN_V68 ADD1: patch probe_shellopen_68.gd (shipped c78a4227 CRLF) with the PODS and PLATE lines. Fiction: a video game. Test code only.
Usage: python -I patch_probe_so1.py <shipped probe> <out probe>   (exact single-occurrence replacements on the LF text; written CRLF)"""
import hashlib, sys
src, dst = sys.argv[1], sys.argv[2]
raw = open(src, 'rb').read()
assert hashlib.sha256(raw).hexdigest().startswith('c78a4227'), 'not the shipped SHELLOPEN probe'
t = raw.decode('utf-8').replace('\r\n', '\n')
def rep(old, new):
    global t
    assert t.count(old) == 1, (t.count(old), old[:80]); t = t.replace(old, new)
rep('''## Args (after --): out=0 skips the player's own rounds;''',
'''## ADD1 (Claude1 03:08Z 9 Dec): PODS = the 4 rear lines (x2: rifle, plasma) the side-pod parts 22/23 stopped in the open air: OPEN must reach the player
##   (8 of 8). PLATE DOWN = rifle lines whose first drawn hit is the LOWERED ramp plate (tests/v68/shellopen/so_plate_68.json: shooters under, beside
##   and behind it; solid lines): OPEN, no round may go through: each must be stopped by the craft no further than 12 cm past the drawn hit (the plate
##   shape takes it, part 4's damage zone; a shell part that stops it earlier is printed as a finding). PLATE UP = the same with the ramp shut (part 4),
##   after the ramp goes back up. Reds (lab only): REACH_SHELLOPEN_CONTROL=nopods (PODS 0 of 8, FAIL),
##   =noplate (PLATE DOWN rounds pass through, FAIL); the switch off fails both.
## Args (after --): out=0 skips the player's own rounds;''')
rep('''const PLASMA_LIFE := 2.2
''', '''const PLASMA_LIFE := 2.2
const PLATE := "res://tests/v68/shellopen/so_plate_68.json"   ## ADD1
const POD_LINES := [   ## ADD1: [feet (craft frame), shooter, aim height]: the MISS lines the side pods stopped (SHELLOPEN 870/874)
	[Vector3(0.0, 2.459, 1.5), Vector3(15.0, 5.0, 29.981), 1.25], [Vector3(0.0, 2.459, 1.5), Vector3(-15.0, 5.0, 29.981), 1.25],
	[Vector3(1.0, 1.941, 3.0), Vector3(15.0, 5.0, 29.981), 1.6], [Vector3(-1.0, 1.941, 3.0), Vector3(-15.0, 5.0, 29.981), 1.6]]
''')
rep('''## TIMING (bare):''', '''## ADD1 PODS: the 4 lines, rifle and plasma: [reached the player, lines, what each got ("1" = the player)]
func _pods(do_bolt: bool) -> Array:
	var ss: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var ok := 0
	var n := 0
	var got := ""
	for L in POD_LINES:
		var fl: Vector3 = L[0]
		game.player.global_position = X * fl
		await physics_frame
		await physics_frame
		var shv: Vector3 = X * (L[1] as Vector3)
		var tgt: Vector3 = X * (fl + Vector3(0, float(L[2]), 0))
		var r := _rifle(ss, shv, tgt)
		got += r
		n += 1
		if r == "1": ok += 1
		if do_bolt:
			var b := _bolt(ss, shv, tgt)
			got += b
			n += 1
			if b == "1": ok += 1
	return [ok, n, got]


## ADD1 PLATE: rifle lines whose first drawn hit is the ramp plate. No round may go through it: "at" = the plate shape took it (a grazing line meets it
## up to ~0.4 m past the drawn face: the shape is 2.5 cm inside) or the craft within 12 cm of the drawn hit; "early" = another shell part stopped it
## more than 12 cm before (a finding: the shell wraps out there); "through" = nothing, something else, or the craft only past the plate (FAIL).
func _plate(lines: Array) -> Dictionary:
	var ss: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	game.player.global_position = X * Vector3(30.0, 0.0, -40.0)
	await physics_frame
	await physics_frame
	var shells: Array = SO._shells(craft)
	var r := {"n": 0, "at": 0, "early": 0, "through": 0, "plate": 0, "zone_ok": 0, "early_max": 0.0, "early_by": {}, "miss": []}
	var AD = load("res://fps/v66/crash/airdmg.gd") if ResourceLoader.exists("res://fps/v66/crash/airdmg.gd") else null   # the game's damage zone lookup
	var z4 := String((shells[4] as Object).get_meta("dmgzone_v66", (shells[4] as Object).get_meta("dmgzone", ""))).to_lower() if shells.size() > 4 else "?"
	for L in lines:
		var o: Vector3 = X * Vector3(float(L["from"][0]), float(L["from"][1]), float(L["from"][2]))
		var hp: Vector3 = X * Vector3(float(L["hit"][0]), float(L["hit"][1]), float(L["hit"][2]))
		var d: Vector3 = X.basis * Vector3(float(L["dir"][0]), float(L["dir"][1]), float(L["dir"][2]))
		var td := o.distance_to(hp)
		var h := _ray(ss, o, o + d * (td + 0.5), mask_shot)
		r.n += 1
		var nm := "nothing"
		var th := INF
		if not h.is_empty():
			th = o.distance_to(h.position as Vector3)
			nm = (h.collider as Node).name if h.collider is Node else "?"
			if h.collider == craft and int(h.get("shape", -1)) >= 0:
				var co := h.collider as CollisionObject3D
				var ow = co.shape_owner_get_owner(co.shape_find_owner(int(h.shape)))
				var on := String((ow as Node).name) if ow is Node else "?"
				if on.begins_with("ShellOpenV68_"):
					nm = on
				else:
					nm = "part %d" % shells.find(ow)
				var is_plate := on.begins_with("ShellOpenV68_add_ramp_plate")
				if is_plate or th <= td + 0.12:
					if is_plate or th >= td - 0.12:
						r.at += 1
						if is_plate:
							r.plate += 1
							if AD == null or String(AD.zone_of(craft, int(h.shape))) == z4: r.zone_ok += 1   # the hull's zone, as part 4 (Rule 21: no immunity)
					else:
						r.early += 1
						r.early_max = maxf(float(r.early_max), td - th)
						var key := nm.split("_")[0] + ("_" + nm.split("_")[1] if nm.begins_with("ShellOpenV68_") else "")
						r.early_by[key] = int(r.early_by.get(key, 0)) + 1
					continue
		r.through += 1
		if (r.miss as Array).size() < 6:
			(r.miss as Array).append("from %s to the drawn plate at %s (cos %.2f): got %s%s" % [str(L["from"]), str(L["hit"]), float(L["cos"]), nm, "" if h.is_empty() else " at %s (%.2f m past the drawn hit)" % [str(_l3(h.position as Vector3)), th - td]])
	return r


func _l3(w: Vector3) -> Vector3:
	return (X.affine_inverse() * w).snapped(Vector3.ONE * 0.01)


## TIMING (bare):''')
rep('''	var miss := await _misses(T, O, "rifle", 12)   # (while OPEN)
''', '''	var miss := await _misses(T, O, "rifle", 12)   # (while OPEN)
	var PT = JSON.parse_string(FileAccess.get_file_as_string(PLATE)) if FileAccess.file_exists(PLATE) else null   # ADD1
	var pods_o: Array = await _pods(do_bolt)
	var pl_dn: Dictionary = await _plate(PT.down if PT is Dictionary else [])
''')
rep('''	var U := await _measure(T, do_bolt, do_out)
''', '''	var U := await _measure(T, do_bolt, do_out)
	var pods_u: Array = await _pods(do_bolt)   # ADD1 (shut again: as before the switch)
	var pl_up: Dictionary = await _plate(PT.up if PT is Dictionary else [])
''')
rep('''	print("SHELLOPEN68 TIMING: %s" % timing)
''', '''	print("SHELLOPEN68 TIMING: %s" % timing)
	print("SHELLOPEN68 PODS: the 4 rear lines past the side pods (%s): OPEN %d of %d reach the player, ramp back up %d of %d (OPEN '%s', up '%s')" % ["rifle + plasma" if do_bolt else "rifle", int(pods_o[0]), int(pods_o[1]), int(pods_u[0]), int(pods_u[1]), String(pods_o[2]), String(pods_u[2])])
	print("SHELLOPEN68 PLATE DOWN: %d rifle lines whose first drawn hit is the lowered ramp plate: stopped at it %d (by the plate shapes %d, damage zone as part 4 on %d), stopped earlier by the shell %d (by %s, up to %.2f m: a finding), THROUGH %d" % [int(pl_dn.n), int(pl_dn.at), int(pl_dn.plate), int(pl_dn.zone_ok), int(pl_dn.early), JSON.stringify(pl_dn.early_by), float(pl_dn.early_max), int(pl_dn.through)])
	for ml in pl_dn.miss:
		print("SHELLOPEN68 PLATE DOWN MISS %s" % ml)
	print("SHELLOPEN68 PLATE UP: %d rifle lines whose first drawn hit is the shut ramp: stopped at it %d, stopped earlier by the shell %d (by %s, up to %.2f m: a finding), THROUGH %d" % [int(pl_up.n), int(pl_up.at), int(pl_up.early), JSON.stringify(pl_up.early_by), float(pl_up.early_max), int(pl_up.through)])
	for ml in pl_up.miss:
		print("SHELLOPEN68 PLATE UP MISS %s" % ml)
	var pods_ok: bool = int(pods_o[0]) == int(pods_o[1]) and int(pods_o[1]) > 0
	var plate_ok: bool = PT is Dictionary and int(pl_dn.n) > 0 and int(pl_dn.through) == 0 and int(pl_dn.zone_ok) == int(pl_dn.plate) and int(pl_up.n) > 0 and int(pl_up.through) == 0
	if not (pods_ok and plate_ok):
		verdict_ok = false
''')
rep('''HOOK %s, BUILT %s, REFUSE %s, TIMING %s, %s, NEW HOLES %d,''', '''HOOK %s, BUILT %s, REFUSE %s, TIMING %s, %s, PODS %d/%d, PLATE DOWN through %d of %d, PLATE UP through %d of %d, NEW HOLES %d,''')
rep('''refuse.split(":")[0], timing.split(":")[0], ", ".join(PackedStringArray(parts)), holes.size(),''', '''refuse.split(":")[0], timing.split(":")[0], ", ".join(PackedStringArray(parts)), int(pods_o[0]), int(pods_o[1]), int(pl_dn.through), int(pl_dn.n), int(pl_up.through), int(pl_up.n), holes.size(),''')
open(dst, 'wb').write(t.replace('\n', '\r\n').encode('utf-8'))
print('wrote', dst, hashlib.sha256(open(dst, 'rb').read()).hexdigest()[:8])
