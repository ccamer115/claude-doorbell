## K4 WAVEMIX attribution by toggling (test code only): wavemix ON as shipped; from the window's start, phases of PHASE_S seconds of game clock
## cycle base -> noproc (the wave vehicles' _process off: the render-side script) -> nophys (their _physics_process off: drive + hover script) ->
## frozen (their bodies frozen: no physics engine work, no script) -> base ... The mean wall ms of each phase kind is printed (WMT lines).
## Only frames with the same Amalgam alive count as the phase start are kept, so the soldiers' own cost does not leak in. Fiction: a video game.
extends "res://tests/v70wmcost/wm_cost.gd"

const PHASE_S := 4.0
const KINDS := ["base", "noproc", "nophys", "frozen"]


func _veh() -> Array:
	var out: Array = []
	for d in WaveMix.drives(surv):
		if d.busy() and d.v != null and is_instance_valid(d.v):
			out.append(d.v)
	return out


func _apply(kind: String, vs: Array) -> void:
	for v in vs:
		(v as Node).set_process(kind != "noproc")
		(v as Node).set_physics_process(kind != "nophys")
		if v is RigidBody3D:
			(v as RigidBody3D).freeze = kind == "frozen"


func _gate_peak() -> void:
	await _until(maxf(E_AT, surv.clock), 900.0)
	var m0: float = surv.clock
	var acc := {}
	for k in KINDS:
		acc[k] = [0.0, 0]
	var ph := 0
	var ph_t: float = surv.clock + 6.0   # settle after the launches
	var kind := "base"
	var alive0 := -1
	_last_us = Time.get_ticks_usec()
	var w0 := Time.get_ticks_msec()
	while surv.clock < m0 + secs and (Time.get_ticks_msec() - w0) < int((secs * 8.0 + 120.0) * 1000.0):
		await process_frame
		var now := Time.get_ticks_usec()
		var wall := (now - _last_us) / 1000.0
		_last_us = now
		if surv.clock >= ph_t:
			kind = KINDS[ph % KINDS.size()]
			ph += 1
			ph_t = surv.clock + PHASE_S
			_apply(kind, _veh())
			alive0 = int(surv.alive_cov)
			continue
		if int(surv.alive_cov) != alive0 or surv.clock < ph_t - PHASE_S + 0.5:   # skip the first 0.5 s of a phase and any frame where alive moved
			continue
		acc[kind][0] += wall
		acc[kind][1] += 1
	_apply("base", _veh())
	var line := ""
	for k in KINDS:
		line += "%s %.2f ms (%d frames)  " % [k, acc[k][0] / maxf(1.0, float(acc[k][1])), int(acc[k][1])]
	print("WMT %d vehicles: %s" % [_veh().size(), line])
