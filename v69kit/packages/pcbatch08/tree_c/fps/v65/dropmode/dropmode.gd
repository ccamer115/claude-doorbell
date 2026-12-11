## V65 lane DROPMODE (S-2026-11-25-V65): dropship HOVER and FLIGHT modes. Everything here is fiction (a video game).
## Costa, 25 Nov: "a toggle key that switches them from forward flight mode to hover mode. In hover mode flying the pelican feels like it does in halo mods,
## it's lumberous but powerful. But it should still feel fast enough to evade things ... somewhat like a battlefield helicopter too. In flight mode maybe the
## wings / engines straighten out and you gain a lot more forward speed but loose the hovering and quick maneuverability. Also in hover mode the wings and
## rear engines angle down. All dropships should have a similar mode."
##
## One state object per dropship controller (fps/actors/dropship/controller.gd, var dropmode_v65; null with the switch off or for a fighter). The controller keeps
## its two existing ticks: HOVER runs tick_hover, FLIGHT runs tick_plane (the same flight code every craft uses). This file only chooses which (plane()),
## lays the mode's profile over a COPY of the craft's tuning (never written back: F6 saves the original), adds pitch-to-move and the dodge to the hover tick,
## levels a banked hull on the way into HOVER, and drives the tilt rig.
## Zone rule (= the NPC rule, loader.npc_mode): open space -> FLIGHT, the hangar -> HOVER, applied when the craft crosses; the key overrides in between.
extends RefCounted

const L := preload("res://fps/v65/dropmode/loader.gd")
const Tilt := preload("res://fps/v65/dropmode/tilt.gd")
const FCTL := preload("res://fps/v67/flightctl/flightctl.gd")   # V67 FLIGHTCTL

var mode := "hover"          # "hover" | "flight": which tick runs
var tilt_b := 0.0            # 0 = HOVER pose, 1 = FLIGHT pose (blended over blend_s)
var since_toggle := 99.0     # seconds since the mode last changed
var toggles := 0
var note := ""               # the last refusal / change, for the HUD line
var key_was_held := false
var space_prev := false
var base: Dictionary = {}
var base_hash := 0
var hover_t: Dictionary = {}
var flight_t: Dictionary = {}
var hover_x: Dictionary = {}
var dodge_t := 0.0
var dodge_cd := 0.0
var dodge_sign := 0.0
var dodge_was := false
var dodges := 0
var overspeed := false
var rig = null
var hash_t := 0      # ticks since the F6 check (base.hash() every 30 ticks, not every tick: per-craft cost)
var tilt_drawn := -1.0
var levelling := false   # into HOVER from a hull past the hover limits (banked, steep, inverted): tick_plane keeps running while it levels
var chosen := false      # the pilot pressed the key since boarding: the zone's automatic pick then leaves the mode alone (fix round, lead card 2: the key wins)
var occ_prev := false
var ramp_t := 99.0       # seconds since a key toggle into FLIGHT: the acceleration ramps in over flight_ramp_s (lead card 3: no kick from a standstill)
var acc0 := 0.0
var bacc0 := 0.0
var dec0 := 0.0
var nh_v68 := false      # V68 NOHANDOVER (banshee_nohandover_v68 / jets_nohandover_v68): a jet given HOVER/FLIGHT by fps/v68/nohandover (FLIGHT = its own numbers, parked/unoccupied = FLIGHT)
var note_t := 99.0       # seconds since `note` was set (the HUD shows it for 3 s)


## Made at the end of the controller's setup(). null = the craft runs exactly as V64.
static func attach(craft) -> Variant:
	if L.on() and load("res://fps/v68/nohandover/nohandover.gd").on_for(String(craft.actor_id)):   # V68 NOHANDOVER
		var n = new()
		n.nh_v68 = true
		n.base = craft.tuning
		n._build(String(craft.actor_id))
		n.space_prev = bool(craft.in_space)
		n.mode = "flight"   # parked and unoccupied: the old jet exactly; the takeoff ends in HOVER (nohandover.after_takeoff)
		n.tilt_b = 1.0
		craft.tuning = n.flight_t
		return n
	if not L.on() or not L.is_dropship(String(craft.actor_id)) or L.craft(String(craft.actor_id)).is_empty():
		return null
	if String(craft.actor_id) in (L.value("vulghost_dropships", []) as Array) and not load("res://fps/v66/vulghost/loader.gd").flag("vulfix_v66"):   # VULGHOST (vulfix_v66): a craft listed here gets HOVER / FLIGHT only with that switch (off = the desert build)
		return null
	var s = new()
	s.base = craft.tuning
	s._build(String(craft.actor_id))
	s.space_prev = bool(craft.in_space)
	s.mode = L.npc_mode("approach") if craft.in_space else L.npc_mode("hover")
	s.tilt_b = 1.0 if s.mode == "flight" else 0.0
	craft.tuning = s.flight_t if s.mode == "flight" else s.hover_t
	if craft.model != null:
		s.rig = Tilt.build(craft.model, String(craft.model.scene_file_path))
		if s.rig != null:
			s.rig.apply(s.tilt_b)
	return s


func _keep(t: Dictionary, key: String, v: float) -> void:
	# a value within 0.2 % of the craft's own keeps the craft's own (FLIGHT = V64's numbers exactly)
	if base.has(key) and absf(v - float(base[key])) <= 0.002 * maxf(absf(float(base[key])), 0.0001):
		t[key] = base[key]
	else:
		t[key] = v


func _build(id: String) -> void:
	base_hash = base.hash()
	var c: Dictionary = load("res://fps/v68/nohandover/nohandover.gd").dropmode_craft(id) if nh_v68 else L.craft(id)   # V68 NOHANDOVER: its own HOVER row; FLIGHT is set below as the craft's own
	var h: Dictionary = c.get("hover", {})
	var f: Dictionary = c.get("flight", {})
	hover_x = h.get("extra", {})
	hover_t = base.duplicate()
	var hyaw := deg_to_rad(float(h.get("turn_dps", 20.0)))
	_keep(hover_t, "hoverMaximum", float(h.top_ms))
	_keep(hover_t, "hoverBoostMaximum", maxf(float(h.top_ms), float(h.boost_ms)))
	_keep(hover_t, "hoverAcceleration", float(h.accel_ms2))
	_keep(hover_t, "hoverBoostAcceleration", 2.0 * float(h.accel_ms2))
	_keep(hover_t, "hoverDeceleration", float(h.top_ms) / maxf(float(h.slide_s), 0.1))
	_keep(hover_t, "strafeMaximum", float(h.strafe_ms))
	_keep(hover_t, "strafeAcceleration", float(hover_x.get("strafe_accel_ms2", base.get("strafeAcceleration", 1.6))))
	_keep(hover_t, "vertical", float(h.climb_ms))
	_keep(hover_t, "verticalAcceleration", float(hover_x.get("vertical_accel_ms2", base.get("verticalAcceleration", 5.0))))
	_keep(hover_t, "yawRate", hyaw)
	_keep(hover_t, "pitchRate", float(base.get("pitchRate", 0.3)) * hyaw / maxf(float(base.get("yawRate", 0.34)), 0.001))
	_keep(hover_t, "angularAcceleration", hyaw / maxf(float(h.response_s), 0.05))
	hover_t["_dec0"] = hover_t["hoverDeceleration"]   # the flare lays over these two and puts them back
	hover_t["_acc0"] = hover_t["hoverAcceleration"]
	flight_t = base.duplicate()
	var fyaw := deg_to_rad(float(f.get("turn_dps", 20.0)))
	_keep(flight_t, "maximum", float(f.top_ms))
	_keep(flight_t, "boostMaximum", maxf(float(f.top_ms), float(f.boost_ms)))
	_keep(flight_t, "acceleration", float(f.accel_ms2))
	_keep(flight_t, "boostAcceleration", 2.0 * float(f.accel_ms2))
	_keep(flight_t, "deceleration", float(f.top_ms) / maxf(float(f.slide_s), 0.1))
	_keep(flight_t, "yawRate", fyaw)
	_keep(flight_t, "pitchRate", float(base.get("pitchRate", 0.3)) * fyaw / maxf(float(base.get("yawRate", 0.34)), 0.001))
	_keep(flight_t, "rollRate", deg_to_rad(float(f.get("roll_dps", 50.0))))
	_keep(flight_t, "angularAcceleration", fyaw / maxf(float(f.response_s), 0.05))
	acc0 = float(flight_t["acceleration"])
	bacc0 = float(flight_t["boostAcceleration"])
	dec0 = float(flight_t["deceleration"])
	if nh_v68:   # V68 NOHANDOVER: FLIGHT = the jet's own numbers exactly (no profile laid over, no ramp)
		flight_t = base.duplicate()
		acc0 = float(flight_t.get("acceleration", 0.0))
		bacc0 = float(flight_t.get("boostAcceleration", 0.0))
		dec0 = float(flight_t.get("deceleration", 0.0))


func set_mode(craft, m: String, why: String) -> void:
	if m == mode:
		return
	mode = m
	since_toggle = 0.0
	toggles += 1
	note = ("FLIGHT mode" if m == "flight" else "HOVER mode") + (" · " + why if why != "" else "")
	note_t = 0.0
	craft.tuning = flight_t if m == "flight" else hover_t
	levelling = m == "hover" and not _level_enough(craft) and not (FCTL.on() and bool(craft.occupied))   # V67 FLIGHTCTL (flightctl_v67): no levelling into HOVER for a pilot (no snap to the horizon); bfheli flies the hull as it is


## Within the hover's limits: no roll and the nose inside the hover pitch limit (tick_hover would snap a steeper nose to the limit in one tick).
func _level_enough(craft) -> bool:
	var lim := deg_to_rad(float(hover_t.get("pitchLimit", 35.0)) - 2.0)
	return absf(craft.global_basis.x.y) <= 0.004 and craft.global_basis.y.dot(Vector3.UP) >= cos(lim) and absf(craft.global_basis.z.y) <= sin(lim)


func plane(_craft) -> bool:
	return mode == "flight" or levelling


## Called first in the controller's tick() (before plane_mode() picks the tick). Returns the command the ticks see: a dropship has no keyboard yaw (Costa, 25 Nov:
## "we should yaw with the mouse as you look, then make z the switch for hover"): the Z/C yaw axis is dropped; the mouse (request_yaw) steers in both modes.
func pre_tick(craft, dt: float, cmd: Dictionary) -> Dictionary:
	hash_t += 1
	if hash_t >= 30:
		hash_t = 0
	if hash_t == 0 and base.hash() != base_hash:   # F6 changed the craft's own numbers: lay the profiles over them again
		_build(String(craft.actor_id))
		craft.tuning = flight_t if mode == "flight" else hover_t
	since_toggle += dt
	note_t += dt
	dodge_t = maxf(0.0, dodge_t - dt)
	dodge_cd = maxf(0.0, dodge_cd - dt)
	# boarding starts a fresh choice
	if bool(craft.occupied) and not occ_prev:
		chosen = false
		if nh_v68:
			load("res://fps/v68/nohandover/nohandover.gd").on_board(craft)   # V68 NOHANDOVER v2: a jet boarded standing still starts in HOVER
	occ_prev = bool(craft.occupied)
	# zone rule (the same mapping the sim's dropships use): into the hangar is always HOVER (no room to fly there); out into open space picks FLIGHT only while the
	# pilot has not pressed the key since boarding (the key wins)
	if bool(craft.in_space) != space_prev and (not nh_v68 or bool(craft.occupied)):   # V68 NOHANDOVER: an unoccupied jet (NPC, parked) never changes mode on the zone rule
		space_prev = bool(craft.in_space)
		if not space_prev:
			set_mode(craft, L.npc_mode("hover"), "hangar")
		elif not chosen:
			set_mode(craft, L.npc_mode("approach"), "open space")
	# the toggle: only the possessed seat reads it (cmd is {} for every other craft), our own held / was-held edge
	var held := false
	if not cmd.is_empty() and bool(craft.occupied) and InputMap.has_action(L.ACTION):
		held = Input.is_action_pressed(L.ACTION)
	if held and not key_was_held:
		if String(craft.flight_state) in ["takeoff", "landing"]:
			note = "Mode change refused · " + String(craft.flight_state) + " in progress"
			note_t = 0.0
		elif String(craft.crash_state) == "crawl":
			note = "Mode change refused · crawling free first"
			note_t = 0.0
		elif mode == "hover" and not bool(craft.in_space) and not bool(L.value("bay_flight", false)) and not load("res://fps/v66/vehsweep/loader.gd").open_air(craft):   # V66 VEHSWEEP (vehsweep_flight_v66): the desert is open air, not the hangar
			note = "Mode change refused · no room to fly in the hangar"
			note_t = 0.0
			chosen = true
		else:
			chosen = true
			var to_flight := mode == "hover"
			set_mode(craft, "flight" if to_flight else "hover", "")
			if to_flight and not nh_v68:   # V68 NOHANDOVER: a jet's FLIGHT has no ramp (its own numbers)
				ramp_t = 0.0
	key_was_held = held
	# FLIGHT from the key: the plane tick's acceleration, boost acceleration and deceleration (its pull up to the speed floor) ramp in from 15 % over flight_ramp_s
	var rs := float(L.value("flight_ramp_s", 3.0))
	if ramp_t < rs + dt:
		ramp_t += dt
		var k := clampf(ramp_t / maxf(rs, 0.05), 0.15, 1.0)
		flight_t["acceleration"] = acc0 * k
		flight_t["boostAcceleration"] = bacc0 * k
		flight_t["deceleration"] = dec0 * k   # tick_plane pulls a zero-throttle craft up to the floor at its DECELERATION (desired < speed is tested before the floor is applied)
	# HOVER never rolls and holds +-pitchLimit: a hull coming out of FLIGHT past those is levelled by the plane tick's own level_plane, at twice its rate,
	# while tick_plane still runs (no snap); tick_hover takes over once it is inside the limits
	if levelling:
		craft.level_plane(dt)
		craft.level_plane(dt)
		if _level_enough(craft):
			levelling = false
	elif mode == "hover" and absf(craft.global_basis.x.y) > 0.004 and not load("res://fps/v66/enginedmg/engines.gd").holds_roll(craft) and not FCTL.active(craft):   # V67 FLIGHTCTL (flightctl_v67): A/D roll the hull now; nothing levels it back (no assists)   # V66 ENGDMG: a dead engine's lean is not levelled away (the engines model owns the roll while it lasts)
		craft.level_plane(dt)
	# HOVER overspeed (just out of FLIGHT): flare down at flare_ms2, not at the slow hover deceleration
	var hv := Vector2(craft.velocity.x, craft.velocity.z).length()
	overspeed = mode == "hover" and hv > float(hover_t.get("hoverBoostMaximum", 20.0)) + 0.5 and load("res://fps/v66/vtolkeep/vtolkeep.gd").clamp_on()   # V66 VTOLKEEP (#92): no flare brake with the switch on
	var fl := float(hover_x.get("flare_ms2", 10.0))
	hover_t["hoverDeceleration"] = maxf(float(hover_t["_dec0"]), fl) if overspeed else float(hover_t["_dec0"])
	hover_t["hoverAcceleration"] = maxf(float(hover_t["_acc0"]), fl) if overspeed else float(hover_t["_acc0"])
	# tilt: the mode's pose, and the HOVER pose whenever the craft sits on its gear
	var parked: bool = bool(craft.landed) or String(craft.flight_state) == "parked"
	var want := 0.0 if (mode == "hover" or parked) else 1.0
	tilt_b = move_toward(tilt_b, want, dt / maxf(float(L.value("blend_s", 1.2)), 0.05))
	if rig != null and tilt_b != tilt_drawn:   # only while the pose moves
		tilt_drawn = tilt_b
		rig.apply(tilt_b)
	if cmd.has("yaw") and not bool(L.value("keyboard_yaw", false)) and not (nh_v68 and mode == "flight"):   # V68 NOHANDOVER: a jet in FLIGHT keeps its own keys
		var c2 := cmd.duplicate()
		c2["yaw"] = 0.0
		return c2
	return cmd


## tick_hover: pitch-to-move and the dodge. `desired` is the world velocity the hover tick wants.
func hover_desired(craft, desired: Vector3, move: Vector2, boost_held: bool, dt: float) -> Vector3:
	if not bool(craft.occupied):
		return desired
	var fwd: Vector3 = -craft.global_basis.z
	fwd.y = 0.0
	if fwd.length_squared() > 0.0001:
		desired += fwd.normalized() * (-float(craft.rotation.x) / 0.65) * float(hover_x.get("pitch_to_move_ms", 0.0))
	var want := boost_held and absf(move.x) > 0.5
	if want and not dodge_was and dodge_cd <= 0.0 and float(craft.boost_charge) >= float(hover_x.get("dodge_charge", 0.25)):
		dodge_t = float(hover_x.get("dodge_s", 0.6))
		dodge_cd = float(hover_x.get("dodge_cooldown_s", 2.5))
		dodge_sign = signf(move.x)
		craft.boost_charge = float(craft.boost_charge) - float(hover_x.get("dodge_charge", 0.25))
		dodges += 1
	dodge_was = want
	if dodge_t > 0.0:
		var local: Vector3 = craft.basis.inverse() * desired
		local.x = dodge_sign * float(hover_x.get("dodge_ms", 18.0))
		desired = craft.basis * local
	return desired


## tick_hover: the lateral acceleration (the dodge's, or the flare's while over hover speed).
func hover_lateral(_craft, lateral: float) -> float:
	if dodge_t > 0.0:
		return float(hover_x.get("dodge_accel_ms2", 26.0))
	if overspeed:
		return maxf(lateral, float(hover_x.get("flare_ms2", 10.0)))
	return lateral


## The HUD's control line for the seated pilot.
func hint(control_hint: String) -> String:
	var k := L.key_label()
	control_hint = control_hint.replace(" · Z/C yaw", "").replace("Mouse pitch/yaw", "Mouse look and yaw")
	if mode == "hover" and not control_hint.contains("Mouse"):
		control_hint = control_hint.replace("VTOL · ", "VTOL · Mouse look and yaw · ")
	var pre := ""   # fix round 4 (CHK2 N1): one short status word, never a second "FLIGHT" (the plane tick's own THROTTLE line already says FLIGHT)
	if note_t < 3.0 and note.begins_with("Mode change refused"):
		pre = note.trim_prefix("Mode change refused · ").to_upper() + " · "   # e.g. NO ROOM TO FLY IN THE HANGAR
	elif levelling:
		pre = "LEVELLING INTO HOVER · "
	if mode == "hover":
		return pre + ("" if levelling else "HOVER · ") + control_hint + " · Shift+A/D dodge · " + k + " mode"   # fix round (lead card 5): short entries, the plate grows by one key row at most
	return pre + control_hint + " · " + k + " mode"
