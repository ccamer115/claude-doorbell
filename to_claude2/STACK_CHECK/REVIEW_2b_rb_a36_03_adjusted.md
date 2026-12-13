FIX FIRST — `RB-A36/03_adjusted.diff` targets old `b0b31650` (conflicting on `main @ ed0cec89`), introduces a `drawn_pos()` mismatch past `60 m` (`m.visible` unchecked), and still leaves moving/airborne craft boardable, 2–3-gear hover landings blocked at `board.gd:34`, and 2 s AI squad re-boarding onto human joiners. (Model: Gemini 4 Carbon High | Base `main @ ed0cec89`, `Astra Drops/RB-A36 LAN polish 2026-12-13/03_adjusted.diff`)

## 1. Base SHA & What `03_adjusted.diff` Changed vs Original Diff 03 (`ed0cec89`)

- **Wrong base SHA:** `03_adjusted.diff` is a full replacement against `b0b31650`, not incremental on `main @ ed0cec89` (`land-g16-1`, where unmodified Diff 03 already landed). Applying it to `ed0cec89` conflicts on all 3 files.
- **`fps/v66/bfflight/doorseat.gd` (`author`, unchanged):** 0 changes from unmodified Diff 03 (`doorseat.gd:67-73,134 @ ed0cec89`).
- **`fps/v67/net/client_world.gd` (Astra adjustment):** Reparents `Label3D` (`l`) between `s.model` (`visible == true`, `<= 60 m`) and `s` (`visible == false`, `> 60 m` under `CrowdV66`) via `host_n.visibility_changed` (`CONNECT_DEFERRED`) at `client_world.gd:261-262 @ ed0cec89`.
- **`fps/v67/vehnet/vehnet.gd` (Astra adjustment):** Keeps `_blocked_craft` and `_door_taken_after_ai_yield` unchanged (`author`, `vehnet.gd:264-275 @ ed0cec89`), and moves `_door_taken_after_ai_yield(v, role)` in `_host_ride` (`vehnet.gd:579-589 @ ed0cec89`) after `wrecked(v)`, `seat_reach_m`, and duplicate `riders`.

---

## 2. What `03_adjusted.diff` Broke & Missed (Why `FIX FIRST`)

1. **New bug in `03_adjusted.diff` — `drawn_pos(nid)` omits `and (m as Node3D).visible` (`fps/v67/net/client_world.gd:271 @ ed0cec89`):**
   - Past `60 m`, `CrowdV66` (`fps/v66/crowd/crowd.gd:136-138 @ ed0cec89`) hides `s.model` and freezes `s.model.position` at its last interpolation offset (`1.6–2.5 m`) while `03_adjusted.diff` reparents `l` onto `s`.
   - `drawn_pos(nid)` still returns the hidden, frozen `s.model.global_position` (`m.is_inside_tree()` is still `true`), breaking `tests/v69lan/six_hold.gd:120 @ ed0cec89` (`off >= 1.5 m`) and skewing `T_VIEW` (`fps/v67/net/world.gd:1023 @ ed0cec89`). *(Astra's staged fixture masked this by zeroing `b.model.global_transform` before moving the camera to `140 m`.)*
2. **Moving & airborne craft still allow boarding (`doorseat.gd:68`, `vehnet.gd:266 @ ed0cec89`):**
   - Unchanged 4-way OR (`flight_state == "parked" or landed or settle.resting or bayexit.at_rest`) still lets players board moving/airborne `FlightHover` craft (`flight_state` stays `"parked"` at `fps/vehicles/flight_hover.gd:65 @ ed0cec89`), `rolltakeoff` runs (`"parked"` at `60 m/s`), and remote-driven LAN craft (`VehNet.holds_body` skips `v.tick()`, freezing `"parked"`, `landed = true`, `settle_j97 == "rest"`, and `real_speed = 0.0` so `bayexit.gd:83` `minf(40.0, 0.0) <= 1.5` passes).
3. **2–3-gear / sloped hover landings still refuse boarding (`fps/v66/bfflight/board.gd:34 @ ed0cec89`):**
   - `controller.stop()` (`fps/actors/dropship/controller.gd:209 @ ed0cec89`) sets `flight_state = "flight"` unless all `4` gear rays hit (`< 25.8°`). `doorseat.pick` offers `"E · Door gun"`, then `possession.gd:60 -> board.gd:34` (`v.can_exit()`, `4` gears + `< 5.7°` + `landed`) refuses the seat (and joiners never sync `v.landed`).
4. **2-second AI squad re-board loop onto human joiner (`fps/v66/bfflight/squad_pilot.gd:55`, `fps/v59/seatdoor/door.gd:377 @ ed0cec89`):**
   - Neither `taken_roles` nor `Door.enter` checks `vehnet.node.riders`, and `_door_taken_after_ai_yield` does not cancel pending `c.jobs[role]` walkers. When Host pilots in Follow mode, `SquadV58._assign_seats` (`fps/v58/squad_v58.gd:416 @ ed0cec89`, every `2.0 s`) puts the yielded AI Marine right back onto the human joiner's door gun.

---

## 3. Clean Incremental Fix on Top of `main @ ed0cec89`

Apply this incremental patch directly to **`main @ ed0cec89`** instead of `03_adjusted.diff`. It keeps Astra's two adjustments, adds `(m as Node3D).visible`, replaces the 4-way OR with live `maxf` speed + `support_count() >= 2` (preserving `c.gear` empty fallback for offline stub test `tests/v66bfflight/run_bfflight_tests.gd:1599 @ ed0cec89`), scopes `board.gd` to `_lan_live()` so `6/6` offline goldens stay byte-identical, clears `settle_j97` on remote pilot seat, and blocks `SquadV58` re-boarding:

```diff
diff --git a/fps/v67/net/client_world.gd b/fps/v67/net/client_world.gd
--- a/fps/v67/net/client_world.gd
+++ b/fps/v67/net/client_world.gd
@@ -259,16 +259,23 @@
 	l.pixel_size = 0.004
 	l.no_depth_test = false
 	var host_n: Node3D = (s.get("model") as Node3D) if s.get("model") is Node3D else s
-	host_n.add_child(l)
+	# CrowdV66 draws far proxies at the body while hiding their posed model.
+	(host_n if host_n.visible else s).add_child(l)
+	if host_n != s:
+		host_n.visibility_changed.connect(func():
+			if is_instance_valid(l) and l.is_inside_tree():
+				var parent := host_n if host_n.visible else s
+				if l.get_parent() != parent:
+					l.reparent(parent, false), Object.CONNECT_DEFERRED)
 
 
 ## The drawn place of a proxy (what the player sees): its model's, else its own
 func drawn_pos(nid: int) -> Variant:
 	var s = by_id.get(nid)
 	if s == null or not is_instance_valid(s):
 		return null
 	var m = s.get("model")
-	if m != null and is_instance_valid(m) and m.is_inside_tree():
+	if m != null and is_instance_valid(m) and m.is_inside_tree() and (m as Node3D).visible:
 		return (m as Node3D).global_position
 	return (s as Node3D).global_position
 
diff --git a/fps/v66/bfflight/doorseat.gd b/fps/v66/bfflight/doorseat.gd
--- a/fps/v66/bfflight/doorseat.gd
+++ b/fps/v66/bfflight/doorseat.gd
@@ -65,7 +65,27 @@
 
 
 static func _boardable(c) -> bool:
-	return String(c.get("flight_state")) == "parked" or bool(c.get("landed")) or load("res://fps/v66/l2feel/settle.gd").resting(c) or load("res://fps/v69/bayexit/bayexit.gd").at_rest(c)
+	if c == null or not is_instance_valid(c) or (c is Node3D and not (c as Node3D).visible):
+		return false
+	var air = load("res://fps/v66/crash/airdmg.gd")
+	if air.is_craft(c) and air.state(c) != "ok":
+		return false
+	if load("res://fps/v58/vehdmg_v58.gd").wrecked(c) or bool(c.get("in_space")) or load("res://fps/v69/rolltakeoff/rolltakeoff.gd").rolling(c):
+		return false
+	var VN = load("res://fps/v67/vehnet/vehnet.gd")
+	var remote_held: bool = VN.holds_body(c)
+	if not remote_held and String(c.get("flight_state")) in ["takeoff", "landing"]:
+		return false
+	var sp: float = VN._motion(c).length()
+	if not remote_held and c.get("real_speed") != null:
+		sp = maxf(sp, float(c.get("real_speed")))
+	if sp > 1.5:
+		return false
+	if not remote_held and load("res://fps/v66/l2feel/settle.gd").resting(c):
+		return true
+	if (c as Object).has_method("support_count") and c.get("gear") is Array and not (c.gear as Array).is_empty():
+		return int(c.support_count()) >= 2
+	return not remote_held and (String(c.get("flight_state")) == "parked" or bool(c.get("landed")))
 
 
 static func pick(game, c, pos: Vector3) -> Dictionary:
diff --git a/fps/v66/bfflight/board.gd b/fps/v66/bfflight/board.gd
--- a/fps/v66/bfflight/board.gd
+++ b/fps/v66/bfflight/board.gd
@@ -33,6 +33,9 @@
 static func may_board(v) -> bool:
 	if v.can_exit():
 		return true
+	var DS = load("res://fps/v66/bfflight/doorseat.gd")
+	if v != null and String(v.get("kind")) == "DROPSHIP" and DS._lan_live() and DS._boardable(v):
+		return true
 	if not on() or not land(v) or L.control == "board_speed":
 		return false
 	return rolling_ok(v) and speed(v) * 3.6 <= float(_cfg().get("board_max_kmh", 40.0))
diff --git a/fps/v67/vehnet/vehnet.gd b/fps/v67/vehnet/vehnet.gd
--- a/fps/v67/vehnet/vehnet.gd
+++ b/fps/v67/vehnet/vehnet.gd
@@ -263,16 +263,21 @@
 
 func _blocked_craft(v) -> bool:
 	var air = load("res://fps/v66/crash/airdmg.gd")
-	var on_ground: bool = str(v.get("flight_state")) == "parked" or bool(v.get("landed")) or load("res://fps/v66/l2feel/settle.gd").resting(v) or load("res://fps/v69/bayexit/bayexit.gd").at_rest(v)
-	return air.is_craft(v) and (not v.visible or air.state(v) != "ok" or not on_ground)
+	return air.is_craft(v) and not load("res://fps/v66/bfflight/doorseat.gd")._boardable(v)
 
 
 func _door_taken_after_ai_yield(v, role: String) -> bool:
 	var D = load("res://fps/v59/seatdoor/door.gd")
 	for e in D.riders(game, v):
 		if String(e.role) == role and not D.is_player(game, e.body):
 			D.exit(game, e.body, "yield")
+	var m = D._mgr(game)
+	var c = m._crew_of(v) if m != null else null
+	if c is Dictionary and (c.get("jobs", {}) as Dictionary).has(role):
+		var jb = c.jobs[role]
+		if jb != null and is_instance_valid(jb):
+			m._drop_job(jb, c)
 	return load("res://fps/v66/bfflight/doorseat.gd")._taken(game, v, role)
 
 
 func _kinematic(v, k: bool) -> void:
@@ -552,6 +557,8 @@
 		if r != null and is_instance_valid(r.body) and r.body.has_method("set_active"):
 			r.body.set_active(false)   # RB-G6: the hidden seated body stops its own gravity / move_and_slide inside the hull
 		v.set("occupied", true)
+		if (v as Object).has_meta("settle_j97"):
+			(v as Object).remove_meta("settle_j97")
 		if role == "driver":
 			var p0: Vector3 = (v as Node3D).global_position
 			drive[i] = {"peer": from, "pos": p0, "rot": (v as Node3D).global_basis.get_rotation_quaternion(), "vel": Vector3.ZERO, "spin": Vector3.ZERO, "rx_ms": now_ms(), "seq": 0, "last_ok_pos": p0, "last_ok_ms": now_ms(), "corr_until_ms": 0}
@@ -576,17 +583,17 @@
 		why = "already seated"
 	elif not _real_row(v, role) or _blocked_craft(v):
 		why = "no available door row"
-	elif _door_taken_after_ai_yield(v, role):
-		why = "seat taken"
 	elif load("res://fps/v58/vehdmg_v58.gd").wrecked(v):
 		why = "wreck"
 	elif (r.body as Node3D).global_position.distance_to((v as Node3D).global_position) > float(val("seat_reach_m", 12.0)) + _motion(v).length() * 0.5:
 		why = "too far from the vehicle"
 	else:
 		for k in riders:
 			if int(riders[k].i) == i and String(riders[k].role) == role and int(riders[k].peer) != from:
 				why = "seat taken"
+	if why == "" and _door_taken_after_ai_yield(v, role):
+		why = "seat taken"
 	if why == "":
 		riders["%d|%d" % [i, from]] = {"i": i, "peer": from, "role": role, "rq": rq}
 		if r != null and is_instance_valid(r.body) and r.body.has_method("set_active"):
 			r.body.set_active(false)   # RB-G6
diff --git a/fps/v66/bfflight/squad_pilot.gd b/fps/v66/bfflight/squad_pilot.gd
--- a/fps/v66/bfflight/squad_pilot.gd
+++ b/fps/v66/bfflight/squad_pilot.gd
@@ -55,6 +55,12 @@
 		var mine := String((v as Object).get_meta("bfdoorseat_v66", ""))
 		if mine != "":
 			out.append(mine)
+		var VN = load("res://fps/v67/vehnet/vehnet.gd")
+		if is_instance_valid(VN.node):
+			var vi: int = VN.node.list.find(v)
+			for rd in VN.node.riders.values():
+				if int(rd.i) == vi and not out.has(String(rd.role)):
+					out.append(String(rd.role))
 	if L.control == "doorpilot_drivefree" or not (crew is Dictionary) or not L.flag("bfdoorpilot_v66") or not on():
 		return out
 	var b = (crew.get("seats", {}) as Dictionary).get(ROLE)
diff --git a/fps/v59/seatdoor/door.gd b/fps/v59/seatdoor/door.gd
--- a/fps/v59/seatdoor/door.gd
+++ b/fps/v59/seatdoor/door.gd
@@ -377,6 +377,14 @@
 			for e in riders(game, host):
 				if String(e.role) == r and e.body != body:
 					holder = e.body
+			if holder == null and ResourceLoader.exists("res://fps/v67/vehnet/vehnet.gd"):
+				var vn = load("res://fps/v67/vehnet/vehnet.gd").node
+				if is_instance_valid(vn):
+					var vi: int = vn.list.find(host)
+					for rd in vn.riders.values():
+						if int(rd.i) == vi and String(rd.role) == r:
+							holder = host
+							break
 			if si.is_empty():
 				why = "No such seat"
 			elif holder != null:
```
