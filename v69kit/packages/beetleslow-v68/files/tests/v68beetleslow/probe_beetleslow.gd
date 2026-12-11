extends "res://tests/v67s4_beetlegun/probe_beetlegun.gd"
## V68 BEETLESLOW gauge (beetleslow_v68). Same boot and stage as the V67S4b BEETLEGUN probe (the desert's parked Titan Beetle, stand-in AI crew, target vehicle
## 220 m ahead, the PLAY.bat env), --gate=guns runs these phases:
##   A (--secs, default 30 s): target sliding gently (+-14 m, as BEETLEGUN). Lines:
##     BS-MAIN-SPEED  main bolt fire-to-contact >= 2.9 s at ~220 m (60 m/s: 3.6 s; V68's 240 m/s = 0.9 s)
##     BS-SEC-SPEED   repeater bolt fire-to-contact >= 2.3 s (75 m/s: 2.9 s; V68's 300 m/s = 0.7 s)
##     BS-DMG         damage per hit on the target vehicle (as VehDmg counts it): main <= 70 (V68 135), repeater <= 6 (V68 10), beam per 0.2 s tick <= 40 (V68 78)
##     BS-BEAM-FRONT  the beam front reaches the target >= 0.7 s after the beam starts (240 m/s: ~0.9 s; V68's 1200 m/s = 0.2 s)
##     BS-SWEEP       (phase C, 8 s: target set 20 deg off the nose) the focus barrel never turns faster than 0.13 rad/s (0.12; V68 0.6) and does swing (0.08+ rad/s)
##     BS-FIRES       every gun still fires and hits (main, repeater, beam 1+ each)
##   B (20 s): target strafes at 8 m/s (triangle +-24 m). Line:
##     BS-DODGE       main + repeater hit share <= 40 % (bolts aimed at where it was miss a mover; V68's fire-time ray landed on it anyway)
## Reds: REACH_BEETLESLOW_V68=off (all FAIL), REACH_BEETLESLOW_CONTROL=nostep (BS-*-SPEED + BS-DODGE FAIL), noscale (DMG, SPEED, FRONT, SWEEP FAIL). Test code only. Fiction: a video game.

const Slow := preload("res://fps/v68/beetleslow/beetleslow.gd")


func _gate_guns() -> void:
	print("BS setup: beetleslow %s (env '%s', control '%s')" % [Slow.on(), OS.get_environment("REACH_BEETLESLOW_V68"), OS.get_environment("REACH_BEETLESLOW_CONTROL")])
	var sg := await _stage()
	if sg.is_empty():
		return
	var beetle: Node3D = sg[0]
	var tgt: Node3D = sg[1]
	var right: Vector3 = sg[3]
	var base: Vector3 = sg[4]
	var crew = load("res://tests/v67s4_beetlegun/crew_stub.gd").new()
	crew.name = "BSCrewStub"
	crew.target = tgt
	game.add_child(crew)
	beetle.set("crew_v58", crew)
	beetle.set("occupied", true)
	beetle.set("was_occ", true)
	beetle.set("role", "driver")
	var st_: Dictionary = BG.stats
	var fires := {"main": [], "sec": []}   # FIFO of fire times; a contact (hit counter step) pops the oldest
	var flights := {"main": [], "sec": []}
	var last := {"main_shots": 0, "main_hits": 0, "sec_shots": 0, "sec_hits": 0}
	var beam_start := -1.0
	var front_t: Array = []
	var prev_yaw := INF
	var rate_max := 0.0
	var ymin := INF
	var ymax := -INF
	var dmg0 := {"main": [0.0, 0], "sec": [0.0, 0], "beam": [0.0, 0]}
	var dur := secs if secs > 0.0 else 30.0
	var nA := int(dur * 60.0)
	var nB := 20 * 60
	var nC := 8 * 60
	var rateC := 0.0
	var prevC := INF
	var dodge0 := {}
	for i in nA + nB + nC:
		var t := float(i) / 60.0
		var p: Vector3
		if i < nA:
			p = base + right * 14.0 * sin(t * 0.18)
		elif i >= nA + nB:   # phase C: the target set 20 deg off the nose and held: the focus barrel must swing onto it
			p = beetle.global_position + (sg[2] as Vector3).rotated(Vector3.UP, deg_to_rad(20.0 if side_deg <= 0.0 else -20.0)) * dist_m
		else:
			if i == nA:
				dodge0 = {"ms": int(st_.main_shots), "mh": int(st_.main_hits), "ss": int(st_.sec_shots), "sh": int(st_.sec_hits)}
			var tb := float(i - nA) / 60.0
			var ph := fmod(tb * 8.0, 96.0)   # 8 m/s triangle over +-24 m
			p = base + right * (ph - 24.0 if ph < 48.0 else 72.0 - ph)
		p.y = Terrain.height_at(p.x, p.z) + 0.6
		tgt.global_position = p
		await physics_frame
		var s: Dictionary = BG.st(beetle)
		if s.is_empty():
			continue
		if i < nA:
			for k in ["main", "sec"]:
				var ns := int(st_[k + "_shots"])
				for j in ns - int(last[k + "_shots"]):
					(fires[k] as Array).append(t)
				last[k + "_shots"] = ns
				var nh := int(st_[k + "_hits"])
				for j in nh - int(last[k + "_hits"]):
					if not (fires[k] as Array).is_empty():
						(flights[k] as Array).append(t - float((fires[k] as Array).pop_front()))
				last[k + "_hits"] = nh
			if String(s.bstate) == "beam":
				if beam_start < 0.0:
					beam_start = t
				if bool(s.hit) and float(s.bt) > 0.0 and beam_start >= 0.0 and front_t.size() < 8 and float(s.contact_s) <= 1.0 / 60.0 + 0.001:   # bt 0 = the frame it turns on: s.hit still holds the last beam's
					front_t.append(t - beam_start)
			else:
				beam_start = -1.0
			var y := float(s.yaw)
			if prev_yaw != INF:
				rate_max = maxf(rate_max, absf(y - prev_yaw) * 60.0)
			prev_yaw = y
			ymin = minf(ymin, y)
			ymax = maxf(ymax, y)
		if i >= nA + nB:
			var yc := float(s.yaw)
			if prevC != INF:
				rateC = maxf(rateC, absf(yc - prevC) * 60.0)
			prevC = yc
			ymin = minf(ymin, yc)
			ymax = maxf(ymax, yc)
		if i % 300 == 0:
			print("BS t %.0f: main %d/%d sec %d/%d beam %d/%d; slow %s" % [t, int(st_.main_shots), int(st_.main_hits), int(st_.sec_shots), int(st_.sec_hits), int(st_.beam_fires), int(st_.beam_hits), str(Slow.stats)])
		if i == nA - 1:
			dmg0 = {"main": [float(st_.main_dmg), int(st_.main_hits)], "sec": [float(st_.sec_dmg), int(st_.sec_hits)], "beam": [float(st_.beam_dmg), int(st_.beam_hits)]}
	var fm: Array = flights.main
	var fs: Array = flights.sec
	var fmin := func(a: Array) -> float:
		var m := INF
		for x in a:
			m = minf(m, float(x))
		return m
	# stepped bolts report their own flight (Slow.stats); the old landing (fire-time ray) only via the FIFO, valid there because every bolt lands
	var mf := float(Slow.stats.main_flight_min) if int(Slow.stats.main_contacts) > 0 else float(fmin.call(fm))
	var sf := float(Slow.stats.sec_flight_min) if int(Slow.stats.sec_contacts) > 0 else float(fmin.call(fs))
	_check("BS-MAIN-SPEED", (fm.size() >= 2 or int(Slow.stats.main_contacts) >= 2) and mf >= 2.9, "main contacts %d/%d, fire-to-contact min %.2f s (bar 2.9)" % [fm.size(), int(Slow.stats.main_contacts), mf])
	_check("BS-SEC-SPEED", (fs.size() >= 3 or int(Slow.stats.sec_contacts) >= 3) and sf >= 2.3, "repeater contacts %d/%d, fire-to-contact min %.2f s (bar 2.3)" % [fs.size(), int(Slow.stats.sec_contacts), sf])
	var per := func(k: String) -> float:
		return float(dmg0[k][0]) / maxf(1.0, float(dmg0[k][1]))
	_check("BS-DMG", float(per.call("main")) <= 70.0 and float(per.call("sec")) <= 6.0 and float(per.call("beam")) <= 40.0 and int(dmg0.main[1]) > 0 and int(dmg0.sec[1]) > 0 and int(dmg0.beam[1]) > 0,
		"per hit: main %.1f (bar 70; V68 135), repeater %.1f (bar 6; V68 10), beam tick %.1f (bar 40; V68 78)" % [float(per.call("main")), float(per.call("sec")), float(per.call("beam"))])
	_check("BS-BEAM-FRONT", front_t.size() >= 1 and float(fmin.call(front_t)) >= 0.7, "beam starts that reached the target %d, start-to-contact min %.2f s (bar 0.7)" % [front_t.size(), float(fmin.call(front_t))])
	rate_max = maxf(rate_max, rateC)
	_check("BS-SWEEP", rate_max <= 0.13 and rateC >= 0.08, "focus barrel max turn %.3f rad/s (bar 0.13; V68 0.6), swinging onto a 20 deg target %.3f rad/s (must turn: 0.08+), yaw span %.3f rad" % [rate_max, rateC, ymax - ymin if ymax > ymin else 0.0])
	_check("BS-FIRES", int(st_.main_hits) >= 1 and int(st_.sec_hits) >= 1 and int(st_.beam_hits) >= 1, "hits: main %d, repeater %d, beam ticks %d" % [int(st_.main_hits), int(st_.sec_hits), int(st_.beam_hits)])
	var dsh := int(st_.main_shots) - int(dodge0.get("ms", 0)) + int(st_.sec_shots) - int(dodge0.get("ss", 0))
	var dh := int(st_.main_hits) - int(dodge0.get("mh", 0)) + int(st_.sec_hits) - int(dodge0.get("sh", 0))
	_check("BS-DODGE", dsh >= 10 and float(dh) / maxf(1.0, float(dsh)) <= 0.4, "strafing target (8 m/s): bolts %d, hits %d (%.0f %%, bar 40 %%)" % [dsh, dh, 100.0 * float(dh) / maxf(1.0, float(dsh))])


func _finish() -> void:
	print("BS table:")
	for ln in lines:
		print("  " + ln)
	print("BS-STATS %s" % str(BG.stats))
	print("BS-SLOW %s" % str(Slow.stats))
	var red := not Slow.on() or OS.get_environment("REACH_BEETLESLOW_CONTROL") != ""
	print("BS-GAUGE: %s (%d)%s" % ["PASS" if fails == 0 else "FAIL", fails, (" RED OK" if fails > 0 else " RED MISSED") if red else ""])
	quit(0 if fails == 0 else 1)
