## C2 scratch (13 Dec, n01/n02): the ri_flyin row with a wall-clock timeline. Every frame (process) and physics tick: wall time spent, the fly-in
## state/phase, the drop-in meta, base drop finished. Prints TL-GAP lines for frames over 25 ms and a TL-SUMMARY per state. Fiction: a video game. Test-only.
extends "res://tests/v69flyin/ri_flyin.gd"

class Last extends Node:
	var mon
	func _physics_process(_d: float) -> void:
		mon.phys_last = Time.get_ticks_usec()

class Mon extends Node:
	var phys_last := 0
	var tree
	var last_us := 0
	var frame := 0
	var rows: Array = []      # [frame, wall_ms, label]
	var phys_us0 := 0
	var phys_max := {}
	var last_n := 0
	var last_r := 0
	var last_o := 0
	var phys_start := 0
	func _label() -> String:
		var g = tree.game
		var f = tree.root.get_node_or_null("DropInV67")
		var st := "-"
		if f != null and f.get("state") != null:
			st = String(f.state) + "/" + String(f.get("phase"))
			var d = f.get("drop")
			if d != null and d.get("finished") != null:
				st += "/drop" + ("done" if bool(d.finished) else "run")
		var m := String(g.get_meta("dropin_v67_state")) if g != null and is_instance_valid(g) and g.has_meta("dropin_v67_state") else "nometa"
		var paused := "P" if (g != null and is_instance_valid(g) and bool(g.get("paused"))) else ""
		return "%s|%s%s|%s" % [m, st, paused, tree._where]
	func _process(_d: float) -> void:
		if OS.get_environment("C2_PRESTEP") == "1" and frame == 40:
			PhysicsServer3D.set_active(true)
			print("TL-PRESTEP physics on at frame 40 (menu still up)")
		if OS.get_environment("C2_PRESTEP") == "1" and frame == 43:
			PhysicsServer3D.set_active(false)
			print("TL-PRESTEP physics off at frame 43")
		var now := Time.get_ticks_usec()
		phys_us0 = now - phys_start if phys_start > 0 else 0
		if last_us > 0:
			var ms := (now - last_us) / 1000.0
			var lb := _label()
			rows.append([frame, ms, lb])
			var nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)); var res := int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)); var objs := int(Performance.get_monitor(Performance.OBJECT_COUNT))
			if ms > 25.0:
				print("TL-GAP frame %d %.1f ms [%s] phys-scripts %.1f ms, phys %.1f ms (start->process) nodes %+d res %+d objs %+d | active %d pairs %d islands %d" % [frame, ms, lb, (phys_last - phys_start) / 1000.0, phys_us0 / 1000.0, nodes - last_n, res - last_r, objs - last_o, int(Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)), int(Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS)), int(Performance.get_monitor(Performance.PHYSICS_3D_ISLAND_COUNT))])
			if frame == 59 or frame == 60 or frame == 61:
				_clusters()
			if frame in [55, 58, 59, 62, 63, 70, 120, 300]:
				print("TL-PHYS frame %d %.1f ms active %d pairs %d islands %d" % [frame, ms, int(Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)), int(Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS)), int(Performance.get_monitor(Performance.PHYSICS_3D_ISLAND_COUNT))])
			last_n = nodes; last_r = res; last_o = objs
		last_us = now
		frame += 1
	func _physics_process(_d: float) -> void:
		phys_start = Time.get_ticks_usec()
	func _proxies() -> void:
		var st: Array = [tree.root]
		while not st.is_empty():
			var n: Node = st.pop_back()
			for ch in n.get_children(): st.append(ch)
			if n is CollisionObject3D and not (n is StaticBody3D) and (n as Node3D).is_inside_tree():
				var co := n as CollisionObject3D
				if co.collision_layer != 0 or co.collision_mask != 0:
					var nsh := 0
					for o in co.get_shape_owners():
						if not co.is_shape_owner_disabled(o): nsh += co.shape_owner_get_shape_count(o)
					if nsh > 0:
						print("TL-LIVE frame %d %s %s at %s layer %d mask %d shapes %d" % [frame, co.get_class(), String(co.get_path()).right(60), str(co.global_position.snapped(Vector3.ONE)), co.collision_layer, co.collision_mask, nsh])
	func _sweeps() -> void:
		var st: Array = [tree.root]; var n_all := 0
		while not st.is_empty():
			var n: Node = st.pop_back()
			for ch in n.get_children(): st.append(ch)
			if n is PhysicsBody3D and (n as Node3D).is_inside_tree():
				n_all += 1
				var rid := (n as PhysicsBody3D).get_rid()
				var srv: Transform3D = PhysicsServer3D.body_get_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM)
				var d := srv.origin.distance_to((n as Node3D).global_position)
				if d > 20.0:
					var co := n as CollisionObject3D
					var nsh := 0
					for o in co.get_shape_owners():
						if not co.is_shape_owner_disabled(o): nsh += co.shape_owner_get_shape_count(o)
					print("TL-SWEEP frame %d %s %s server %s node %s (%.0f m) layer %d mask %d shapes %d mode %s" % [frame, n.get_class(), String(n.get_path()).right(70), str(srv.origin.snapped(Vector3.ONE)), str((n as Node3D).global_position.snapped(Vector3.ONE)), d, co.collision_layer, co.collision_mask, nsh, str(PhysicsServer3D.body_get_mode(rid))])
		print("TL-SWEEP frame %d checked %d bodies" % [frame, n_all])
	func _resync() -> void:
		var st: Array = [tree.root]; var n_fix := 0
		while not st.is_empty():
			var n: Node = st.pop_back()
			for ch in n.get_children(): st.append(ch)
			if n is PhysicsBody3D and (n as Node3D).is_inside_tree():
				var rid := (n as PhysicsBody3D).get_rid()
				if PhysicsServer3D.body_get_mode(rid) != PhysicsServer3D.BODY_MODE_KINEMATIC: continue
				var srv: Transform3D = PhysicsServer3D.body_get_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM)
				if srv.origin.distance_to((n as Node3D).global_position) > 20.0:
					PhysicsServer3D.body_set_mode(rid, PhysicsServer3D.BODY_MODE_STATIC)
					PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM, (n as Node3D).global_transform)
					PhysicsServer3D.body_set_mode(rid, PhysicsServer3D.BODY_MODE_KINEMATIC)
					n_fix += 1
		print("TL-RESYNC frame %d fixed %d" % [frame, n_fix])
	func _clusters() -> void:
		if frame == 59: _sweeps()
		if frame == 59 and OS.get_environment("C2_RESYNC") == "1": _resync()
		if frame == 60 or frame == 61: _proxies()
		var cells := {}
		var stack: Array = [tree.root]
		while not stack.is_empty():
			var n: Node = stack.pop_back()
			for ch in n.get_children(): stack.append(ch)
			if n is CollisionObject3D and (n as Node3D).is_inside_tree():
				var co := n as CollisionObject3D
				if co.get_shape_owners().is_empty() or co.process_mode == Node.PROCESS_MODE_DISABLED: continue
				var nsh := 0
				for o in co.get_shape_owners():
					if not co.is_shape_owner_disabled(o): nsh += co.shape_owner_get_shape_count(o)
				var pp := co.global_position
				var k := "%d,%d,%d" % [int(floor(pp.x / 50.0)), int(floor(pp.y / 50.0)), int(floor(pp.z / 50.0))]
				if not cells.has(k): cells[k] = [0, 0, {}]
				cells[k][0] += 1; cells[k][1] += nsh
				var cls := co.get_class() + ":" + String(co.name).left(18)
				cells[k][2][cls] = int(cells[k][2].get(cls, 0)) + 1
		if frame == 59 or frame == 61:
			var big: Array = []
			var st2: Array = [tree.root]
			var kinds := {}
			while not st2.is_empty():
				var n: Node = st2.pop_back()
				for ch in n.get_children(): st2.append(ch)
				if n is CollisionObject3D and not (n is StaticBody3D) and (n as Node3D).is_inside_tree():
					var co := n as CollisionObject3D
					var nsh := 0
					for o in co.get_shape_owners():
						if not co.is_shape_owner_disabled(o): nsh += co.shape_owner_get_shape_count(o)
					var kk := co.get_class()
					if not kinds.has(kk): kinds[kk] = [0, 0]
					kinds[kk][0] += 1; kinds[kk][1] += nsh
					big.append([nsh, "%s %s at %s layer %d mask %d mon %s" % [co.get_class(), co.get_path(), str(co.global_position.snapped(Vector3.ONE)), co.collision_layer, co.collision_mask, str(co.get("monitoring"))]])
			print("TL-KINDS ", kinds)
			var st3: Array = [tree.root]; var agg := {}
			while not st3.is_empty():
				var n: Node = st3.pop_back()
				for ch in n.get_children(): st3.append(ch)
				if n is Area3D and (n as Node3D).is_inside_tree():
					var a := n as Area3D
					var sz := "-"
					for o in a.get_shape_owners():
						if a.shape_owner_get_shape_count(o) > 0:
							var sh = a.shape_owner_get_shape(o, 0)
							sz = sh.get_class() + (str(sh.size) if sh.get("size") != null else (str(sh.radius) if sh.get("radius") != null else ""))
					var key := "%s mon %s monable %s layer %d mask %d shape %s parent %s" % [String(a.name).left(20), str(a.monitoring), str(a.monitorable), a.collision_layer, a.collision_mask, sz, String(a.get_parent().name).left(24)]
					agg[key] = int(agg.get(key, 0)) + 1
			for k in agg: print("TL-AREA x%d %s" % [agg[k], k])
			big.sort_custom(func(a, b): return a[0] > b[0])
			for i in mini(15, big.size()): print("TL-BIG shapes %d %s" % [big[i][0], String(big[i][1]).right(170)])
		var ks := cells.keys(); ks.sort_custom(func(a, b): return cells[a][1] > cells[b][1])
		for i in mini(6, ks.size()):
			var k = ks[i]; var top: Array = cells[k][2].keys(); top.sort_custom(func(a, b): return cells[k][2][a] > cells[k][2][b])
			print("TL-CLUSTER frame %d cell50m %s bodies %d shapes %d e.g. %s" % [frame, k, cells[k][0], cells[k][1], ", ".join(top.slice(0, 6).map(func(x): return "%s x%d" % [x, cells[k][2][x]]))])
	func summary() -> void:
		var by := {}
		for r in rows:
			var k := String(r[2]).split("|")[0] + "|" + String(r[2]).split("|")[1]
			if not by.has(k): by[k] = [0, 0.0, 0.0, 0]
			by[k][0] += 1; by[k][1] += r[1]; by[k][2] = maxf(by[k][2], r[1])
			if r[1] > 33.4: by[k][3] += 1
		for k in by:
			print("TL-SUMMARY %-40s frames %5d  mean %6.2f ms  max %7.1f ms  over33ms %d" % [k, by[k][0], by[k][1] / maxf(1, by[k][0]), by[k][2], by[k][3]])
		var srt := rows.duplicate(); srt.sort_custom(func(a, b): return a[1] > b[1])
		for i in mini(12, srt.size()):
			print("TL-TOP %2d frame %5d %8.1f ms [%s]" % [i + 1, srt[i][0], srt[i][1], srt[i][2]])

var mon: Mon

func _initialize() -> void:
	if OS.get_environment("C2_STARTMODE") != "": FL.override["start_mode"] = OS.get_environment("C2_STARTMODE")
	if OS.get_environment("C2_NOBASEDROP") == "1": FL.override["base_drop"] = false
	super._initialize()
	mon = Mon.new(); mon.tree = self; mon.process_priority = -1000; mon.process_physics_priority = -1000; mon.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child.call_deferred(mon)
	var la := Last.new(); la.mon = mon; la.process_priority = 1000; la.process_physics_priority = 1000; la.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child.call_deferred(la)

func _finish(verdict: String, text: String) -> void:
	if not done and mon != null:
		var f = root.get_node_or_null("DropInV67")
		if f != null:
			print("TL-FLYIN begin_us %s tick_us_max %s ticks %s tick_us_sum %s" % [str(f.get("begin_us")), str(f.get("tick_us_max")), str(f.get("ticks")), str(f.get("tick_us_sum"))])
		mon.summary()
	super._finish(verdict, text)
