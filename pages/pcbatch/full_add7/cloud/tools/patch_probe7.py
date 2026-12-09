"""ADD7 (EDGECAPS_V68 FULL ADDENDUM 7, Claude2 9 Dec 2026): patch the ADD6 probe_e2_68.gd (f16ddd29, CRLF) with the death gate.
Fiction: a video game. Test code only. Usage: python -I patch_probe7.py <add6 probe> <out probe>
Claude1 03:18Z 9 Dec (PC 34e on FULL_ADD6: 3 LOCKED walks, all while the death camera ran): walks sampled while the player is dead or in the
death camera must not count; pause the walk gauge on death, resume after the respawn; a red that keeps counting through the death camera.
Every edit is an exact, single-occurrence text replacement on the LF text; the output is written CRLF like the input."""
import hashlib
import sys

src, dst = sys.argv[1], sys.argv[2]
raw = open(src, 'rb').read()
assert hashlib.sha256(raw).hexdigest().startswith('f16ddd29'), 'not the ADD6 probe'
t = raw.decode('utf-8').replace('\r\n', '\n')


def rep(old, new, count=1):
    global t
    n = t.count(old)
    assert n == count, (n, old[:90])
    t = t.replace(old, new)


# ---- header ---------------------------------------------------------------------------------------------------------------------------------------
rep('## Lines: E2EDGE68 CRAFT ..., E2EDGE68 WALK ..., E2EDGE68 ROUTE ..., E2EDGE68 ROUTES ..., E2EDGE68 LOCK ..., E2EDGE68 SWEEP ..., E2EDGE68 JAMB34C ..., E2EDGE68 REFUSE ..., E2HOLD ..., E2EDGE68: <verdict>',
    '''## DEATH GATE (ADD7, Claude1 03:18Z 9 Dec: the PC's 34e on FULL_ADD6 locked 3 walks, all while the death camera ran: walk 309 SWEEP
##   'Dragonfly bomb', 324 / 339 JAMB34C 'Crushed by a falling craft'; E2 caps stay ON). Walks sampled while the player is dead or in the death
##   camera do not count. A small node (DeathGate, after the game every physics tick, reads only) marks the current walk when the player's
##   deaths go up, the death camera node C1DeathCam is there, or health is 0. Every gauged walk (ROUTES, LOCK, SWEEP, JAMB34C: put, W held,
##   the 8-direction gauge at the stop) runs under the gate: before it starts the probe waits while the player is dead (pause), then 0.5 s;
##   a marked walk is not counted ("E2EDGE68 DEATHGATE walk <n> ...: paused") and is walked again after the respawn with the same walk number
##   (resume); after 4 marked tries it is VOID (not counted; the verdict says VOID, never PASS). With no death the walks run tick for tick as
##   ADD6 (same walk numbers, same results). The --redhold red (ADD6) measures during the camera on purpose and is not gated.
##   killat=<n>,<n>,... forces one death (game.vitals.damage) at the start of those walks (first try only): the PC's three, killat=309,324,339.
##   RED --redcount: the gate marks but does not pause (ADD6 counting, "counted through"); with killat=309,324,339 the row must FAIL with
##   LOCKED on exactly walks 309, 324 and 339.
## Lines: E2EDGE68 CRAFT ..., E2EDGE68 WALK ..., E2EDGE68 ROUTE ..., E2EDGE68 ROUTES ..., E2EDGE68 LOCK ..., E2EDGE68 SWEEP ..., E2EDGE68 JAMB34C ..., E2EDGE68 REFUSE ..., E2EDGE68 DEATHGATE ..., E2HOLD ..., E2EDGE68: <verdict>''')

# ---- state ----------------------------------------------------------------------------------------------------------------------------------------
rep('var phase := "SETUP"   ## ADD6: ROUTES / LOCK / SWEEP / JAMB34C / RED\n',
    '''var phase := "SETUP"   ## ADD6: ROUTES / LOCK / SWEEP / JAMB34C / RED
var dg_on := true       ## ADD7 death gate on; --redcount = off (ADD6 counting: a walk during the death camera counts)
var dg_spoil := false   ## ADD7: set by DeathGate when the current walk saw a death, the death camera or health 0
var dg_why := ""        ## ADD7: what the gate saw first in the current walk
var dg_try := 0         ## ADD7: 0 = the first try of a walk, 1.. = again after the respawn
var dg_n := {"paused": 0, "void": 0, "counted": 0, "kills": 0, "wait_ticks": 0}
var dg_gate = null      ## ADD7: the DeathGate node
var kill_at := []       ## ADD7 killat=: walks that start with one forced death (first try only)
const DG_TRIES := 4
const DG_WAIT_S := 30.0
''')

# ---- _put: the walk line says "again" on a redo; killat ------------------------------------------------------------------------------------------
rep('''	walk_no += 1
	if hm != null:
		hm.new_walk(walk_no, phase)
	await _f(6)''',
    '''	walk_no += 1
	if hm != null:
		hm.new_walk(walk_no, phase if dg_try == 0 else "%s again (try %d)" % [phase, dg_try + 1])
	if dg_try == 0 and kill_at.has(walk_no):
		await _dg_kill(walk_no)
	await _f(6)''')

# ---- the gated walk, the gated route, the wait, the forced death -------------------------------------------------------------------------------
rep('''## the verdict zones, craft frame:''',
    '''## ADD7 DEATH GATE: one walk under the gate: put at start_w, W held for ticks in dir_w, the 8-direction gauge at the stop (fast = _dead8_fast);
## ticks 0 = the gauge at start_w only (no put, as JAMB34C's pose). near_m >= 0: no gauge when the stop is farther than near_m from near (craft
## frame; LOCK walk-ins) -> [stop, -1]. Paused while the player is dead; a walk the gate marked is walked again (same walk number) after the
## respawn; DG_TRIES marked tries -> [stop, -2] (VOID, not counted). Returns [stop (world), dead count].
func _walk(start_w: Vector3, dir_w: Vector3, ticks: int, crouch: bool, fast: bool, near := Vector3.INF, near_m := -1.0) -> Array:
	var w0 := walk_no
	var r := [start_w, -2]
	var counted := false
	for k in DG_TRIES:
		dg_try = k
		await _dg_wait()
		walk_no = w0
		dg_spoil = false
		dg_why = ""
		var e := start_w
		if ticks > 0:
			await _put(start_w, crouch)
			e = await _hold(dir_w, ticks, crouch)
		var d := -1
		if near_m < 0.0 or _l(e).distance_to(near) <= near_m:
			if fast:
				d = await _dead8_fast(e, crouch)
			else:
				d = await _dead8(e, crouch)
		r = [e, d]
		if not _dg_marked(d):
			counted = true
			break
	dg_try = 0
	if not counted:
		r = [r[0], -2]
		_dg_void()
	return r


## ADD7: a route (several legs) under the gate, as _walk; a VOID route has "void": true
func _route_g(name: String, wps: Array, crouch: bool) -> Dictionary:
	var w0 := walk_no
	var o := {}
	var counted := false
	for k in DG_TRIES:
		dg_try = k
		await _dg_wait()
		walk_no = w0
		dg_spoil = false
		dg_why = ""
		o = await _route(name, wps, crouch)
		if not _dg_marked(-1 if bool(o.ok) else int(o.dead)):
			counted = true
			break
	dg_try = 0
	if not counted:
		o["void"] = true
		_dg_void()
	return o


## ADD7: did the gate mark this try? With the gate on, a marked try is not counted (printed, walked again); with --redcount it counts.
func _dg_marked(d: int) -> bool:
	if not dg_spoil:
		return false
	if not dg_on:
		dg_n.counted = int(dg_n.counted) + 1
		print("E2EDGE68 DEATHGATE (red --redcount) walk %d %s: %s during the walk, counted through (%d of 8 dead)" % [walk_no, phase, dg_why, d])
		return false
	dg_n.paused = int(dg_n.paused) + 1
	print("E2EDGE68 DEATHGATE walk %d %s (try %d): paused, %s during the walk; %d of 8 dead not counted; walked again after the respawn" % [walk_no, phase, dg_try + 1, dg_why, d])
	return true


func _dg_void() -> void:
	dg_n.void = int(dg_n.void) + 1
	print("E2EDGE68 DEATHGATE walk %d %s: VOID, the gate marked all %d tries (%s); not counted" % [walk_no, phase, DG_TRIES, dg_why])


## ADD7 pause: wait while the player is dead or the death camera runs (up to DG_WAIT_S), then 0.5 s
func _dg_wait() -> void:
	if not dg_on or dg_gate == null or dg_gate.dead_now() == "":
		return
	var k := 0
	while dg_gate.dead_now() != "" and k < int(DG_WAIT_S * 60.0):
		await physics_frame
		k += 1
	await _f(30)
	dg_n.wait_ticks = int(dg_n.wait_ticks) + k + 30


## ADD7 killat: one forced death at the start of walk k (as ADD6 --redhold: game.vitals.damage until deaths goes up, at most 10 calls)
func _dg_kill(k: int) -> void:
	var vit = game.get("vitals")
	if vit == null or not (vit is Object) or not vit.has_method("damage") or vit.get("deaths") == null:
		print("E2EDGE68 DEATHGATE killat walk %d: this game has no vitals.damage / deaths: no forced death" % k)
		return
	var dn0 := int(vit.get("deaths"))
	var tries := 0
	while int(vit.get("deaths")) == dn0 and tries < 10:
		vit.damage(1000.0, "E2DEATHGATE killat walk %d" % k)
		tries += 1
		await physics_frame
	dg_n.kills = int(dg_n.kills) + 1
	print("E2EDGE68 DEATHGATE killat: forced death at the start of walk %d %s (deaths %d -> %d after %d calls; the death camera %s)" % [k, phase, dn0, int(vit.get("deaths")), tries, "running" if game.get_node_or_null("C1DeathCam") != null else "not running"])


## the verdict zones, craft frame:''')

# ---- ROUTES ----------------------------------------------------------------------------------------------------------------------------------------
rep('''			var o: Dictionary = await _route(r[0], r[1], crouch)
			if o.ok: n_ok += 1''',
    '''			var o: Dictionary = await _route_g(r[0], r[1], crouch)
			if o.get("void", false): print("E2EDGE68 ROUTE %s %s: VOID (death gate)" % ["crouched" if crouch else "standing", o.name])
			elif o.ok: n_ok += 1''')

# ---- LOCK replay -----------------------------------------------------------------------------------------------------------------------------------
rep('''		var crouch: bool = bool(w[2])
		await _put(_floor_w(w[0]), crouch)
		var an := deg_to_rad(float(w[1]))
		var e: Vector3 = await _hold(craft.global_basis * Vector3(cos(an), 0, sin(an)), 90, crouch)
		var d := await _dead8(e, crouch)
		walks += 1''',
    '''		var crouch: bool = bool(w[2])
		var an := deg_to_rad(float(w[1]))
		var wr: Array = await _walk(_floor_w(w[0]), craft.global_basis * Vector3(cos(an), 0, sin(an)), 90, crouch, false)
		var e: Vector3 = wr[0]
		var d: int = wr[1]
		walks += 1''')

# ---- LOCK walk-ins ---------------------------------------------------------------------------------------------------------------------------------
rep('''			await _put(fw, crouch)
			var dir := LOCK_POSE - from
			dir.y = 0.0
			var e: Vector3 = await _hold(craft.global_basis * dir.normalized(), 150, crouch)
			walks += 1
			if _l(e).distance_to(LOCK_POSE) > 0.4:
				continue
			var d := await _dead8(e, crouch)''',
    '''			var dir := LOCK_POSE - from
			dir.y = 0.0
			var wr: Array = await _walk(fw, craft.global_basis * dir.normalized(), 150, crouch, false, LOCK_POSE, 0.4)
			var e: Vector3 = wr[0]
			walks += 1
			if int(wr[1]) < 0:
				continue
			var d: int = wr[1]''')

# ---- SWEEP -----------------------------------------------------------------------------------------------------------------------------------------
rep('''						await _put(fw, crouch)
						var an := deg_to_rad(hd)
						var e: Vector3 = await _hold(craft.global_basis * Vector3(cos(an), 0, sin(an)), 90, crouch)
						var d := await _dead8_fast(e, crouch)
						sw_walks += 1''',
    '''						var an := deg_to_rad(hd)
						var wr: Array = await _walk(fw, craft.global_basis * Vector3(cos(an), 0, sin(an)), 90, crouch, true)
						var e: Vector3 = wr[0]
						var d: int = wr[1]
						if d == -2:
							continue
						sw_walks += 1''')
rep('''					await _put(fw2, crouch)
					var an2 := deg_to_rad(float(hd2))
					var e2: Vector3 = await _hold(craft.global_basis * Vector3(cos(an2), 0, sin(an2)), 90, crouch)
					var d2 := await _dead8_fast(e2, crouch)
					sw_walks += 1''',
    '''					var an2 := deg_to_rad(float(hd2))
					var wr2: Array = await _walk(fw2, craft.global_basis * Vector3(cos(an2), 0, sin(an2)), 90, crouch, true)
					var e2: Vector3 = wr2[0]
					var d2: int = wr2[1]
					if d2 == -2:
						continue
					sw_walks += 1''')

# ---- JAMB34C ---------------------------------------------------------------------------------------------------------------------------------------
rep('''	await _put(_floor_w(P34C_START), true)
	var a0 := deg_to_rad(P34C_HD)
	var e0: Vector3 = await _hold(craft.global_basis * Vector3(cos(a0), 0, sin(a0)), 90, true)
	var d0 := await _dead8(e0, true)''',
    '''	var a0 := deg_to_rad(P34C_HD)
	var wr0: Array = await _walk(_floor_w(P34C_START), craft.global_basis * Vector3(cos(a0), 0, sin(a0)), 90, true, false)
	var e0: Vector3 = wr0[0]
	var d0: int = wr0[1]''')
rep('''			var dp := await _dead8(fw, crouch)
			o.walks = int(o.walks) + 1''',
    '''			var wrp: Array = await _walk(fw, Vector3.ZERO, 0, crouch, false)
			var dp: int = wrp[1]
			if dp == -2:
				pose_s.append("%s %s: VOID (death gate)" % ["-x" if side > 0.0 else "+x", "crouched" if crouch else "standing"])
				continue
			o.walks = int(o.walks) + 1''')
rep('''				await _put(fw2, true)
				var an := deg_to_rad(hd)
				var e: Vector3 = await _hold(craft.global_basis * Vector3(cos(an), 0, sin(an)), 90, true)
				var d := await _dead8_fast(e, true)
				n_sw += 1''',
    '''				var an := deg_to_rad(hd)
				var wr: Array = await _walk(fw2, craft.global_basis * Vector3(cos(an), 0, sin(an)), 90, true, true)
				var e: Vector3 = wr[0]
				var d: int = wr[1]
				n_sw += 1''')
rep('''			await _put(fw3, true)
			var e3: Vector3 = await _hold(craft.global_basis * (-dir), 150, true)
			var d3 := await _dead8_fast(e3, true)''',
    '''			var wr3: Array = await _walk(fw3, craft.global_basis * (-dir), 150, true, true)
			var e3: Vector3 = wr3[0]
			var d3: int = wr3[1]''')
rep('''func _j_note(o: Dictionary, what: String, e: Vector3, d: int) -> void:
	o.walks = int(o.walks) + 1''',
    '''func _j_note(o: Dictionary, what: String, e: Vector3, d: int) -> void:
	if d == -2:   # ADD7: VOID (death gate), not counted
		return
	o.walks = int(o.walks) + 1''')

# ---- _run: args, the gate node ----------------------------------------------------------------------------------------------------------------------
rep('''		root.add_child(hm)
	var n0: int = U.nudges''',
    '''		root.add_child(hm)
	for a4 in OS.get_cmdline_user_args():   # ADD7
		if String(a4) == "--redcount":
			dg_on = false
		elif String(a4).begins_with("killat="):
			for s4 in String(a4).substr(7).split(",", false):
				kill_at.append(int(s4))
	dg_gate = DeathGate.new()
	dg_gate.setup(self, game)
	root.add_child(dg_gate)
	print("E2EDGE68 DEATHGATE: %s; vitals %s, the death camera node C1DeathCam; killat %s" % [
		"on (a walk the player died in, or walked in the death camera, is paused and walked again after the respawn)" if dg_on else "RED --redcount (marks, keeps counting through the death camera as ADD6)",
		"found" if dg_gate.vit != null else "none (bare: nothing to gate)", str(kill_at)])
	var n0: int = U.nudges''')

# ---- verdict ---------------------------------------------------------------------------------------------------------------------------------------
rep('''	var pass_all: bool = on and walk_ok and res[false] == R.size() and res[true] == R.size() and locked.is_empty() and sw_locked.is_empty() and bool(jb.ok) and refuse_ok and sd == 0
	print("E2EDGE68: %s (edgecaps_v68 %s, mode %s)''',
    '''	var pass_all: bool = on and walk_ok and res[false] == R.size() and res[true] == R.size() and locked.is_empty() and sw_locked.is_empty() and bool(jb.ok) and refuse_ok and sd == 0
	var dg_void: bool = int(dg_n.void) > 0
	print("E2EDGE68 DEATHGATE: %s; %d walks paused (the player died or the death camera ran) and walked again after the respawn, %d VOID, %d counted through the death camera (red only); forced deaths %d (killat %s); waited %.1f s for respawns" % [
		"on" if dg_on else "RED --redcount", int(dg_n.paused), int(dg_n.void), int(dg_n.counted), int(dg_n.kills), str(kill_at), int(dg_n.wait_ticks) / 60.0])
	print("E2EDGE68: %s (edgecaps_v68 %s, mode %s)''')
rep('''		"PASS" if pass_all else "FAIL", "on" if on else "off", mode, have, fixed_n,''',
    '''		("VOID" if dg_void else "PASS") if pass_all else "FAIL", "on" if on else "off", mode, have, fixed_n,''')
rep('''	quit(0 if pass_all else 1)


func _clear(''', '''	quit(0 if pass_all and not dg_void else 1)


func _clear(''')

# ---- the DeathGate node (at the end) -------------------------------------------------------------------------------------------------------------
t = t.rstrip('\n') + '''


## ADD7 DEATH GATE node: after the game every physics tick (process_physics_priority 100001); reads only. Marks the probe's current walk when
## the player's deaths go up, the death camera node C1DeathCam is there, or health is 0.
class DeathGate extends Node:
	var P
	var game
	var vit = null
	var dn_prev := -1

	func setup(p, g) -> void:
		P = p
		game = g
		name = "E2DeathGateV68"
		process_physics_priority = 100001
		var v = game.get("vitals")
		if v != null and (v is Object) and v.get("deaths") != null and v.get("health") != null:
			vit = v
			dn_prev = int(v.get("deaths"))

	func dead_now() -> String:
		if game.get_node_or_null("C1DeathCam") != null:
			return "the death camera"
		if vit != null and float(vit.get("health")) <= 0.0:
			return "health 0"
		return ""

	func _physics_process(_dt: float) -> void:
		var why := dead_now()
		if vit != null:
			var dn := int(vit.get("deaths"))
			if dn != dn_prev:
				why = "a death (deaths %d -> %d, last damage '%s')" % [dn_prev, dn, str(vit.get("last_damage"))]
				dn_prev = dn
				if P.dg_spoil and not String(P.dg_why).begins_with("a death"):
					P.dg_why = why
		if why != "" and not P.dg_spoil:
			P.dg_spoil = true
			P.dg_why = why
'''
open(dst, 'wb').write(t.replace('\n', '\r\n').encode('utf-8'))
print('wrote', dst, hashlib.sha256(open(dst, 'rb').read()).hexdigest())
