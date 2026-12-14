extends SceneTree
## R2N tier 2b probe (cloud only, not part of the diff): dumps the worlds the one builder makes (the R23 hangar via tests/merge02/lib.gd,
## both boarding scenes, the piece-map editor with the sample map, the ground) with tests/v59/l4b/hangar_dump.gd, one file per scene, to compare before/after the fold.
const Dump := preload("res://tests/v59/l4b/hangar_dump.gd")
const Lib := preload("res://tests/merge02/lib.gd")
var out_dir := ""

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--out="):
			out_dir = String(a).trim_prefix("--out=")
	create_timer(400.0).timeout.connect(func(): print("SCENEDUMP WATCHDOG"); quit(3))
	_run.call_deferred()

func _write(name: String, rows: PackedStringArray) -> void:
	var f := FileAccess.open(out_dir.path_join(name + ".txt"), FileAccess.WRITE)
	for r in rows:
		f.store_line(r)
	f.close()
	print("SCENEDUMP %s %d rows" % [name, rows.size()])

func _scene(name: String, path: String, ship: String) -> void:
	if path.ends_with("builder.tscn"):
		OS.set_environment("REACH_BUILDER_MAP", "bots_demo")
	var b: Node = (load(path) as PackedScene).instantiate()
	if ship != "":
		b.ship_id = ship
	root.add_child(b)
	for i in 8:
		await physics_frame
	var rows := Dump.rows_of_tree(b)
	var names: Array = []
	for n in b.find_children("*", "Node3D", true, false):
		if n.has_meta("piece"):
			names.append("%s|%s" % [n.name, str(n.get_meta("piece"))])
	names.sort()
	rows.append("meta|piece_nodes|%d:%s" % [names.size(), str(names.hash())])
	_write(name, rows)
	b.queue_free()
	for i in 5:
		await physics_frame
	OS.set_environment("REACH_BUILDER_MAP", "")

func _run() -> void:
	var w: Dictionary = await Lib.world(self, false, false)
	_write("hangar", Dump.rows(w.demo, w.director))
	(w.demo as Node).queue_free()
	for i in 30:
		await physics_frame
	await _scene("board_spirit", "res://fps/board/board.tscn", "spirit")
	await _scene("board_kerel", "res://fps/board/board.tscn", "kerel")
	await _scene("builder", "res://fps/builder/builder.tscn", "")
	await _scene("ground", "res://fps/v58/ground_v58.tscn", "")
	print("SCENEDUMP DONE")
	quit(0)
