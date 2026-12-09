extends Node3D
const Inputs = preload("res://fps/systems/input_router.gd")
## MOTH flight lab, bare mode (Claude2, 9 Dec 2026; used by tests/v68moth/gauge_moth.gd --lab). Test code only. Fiction: a video game.
## A flat ground (top at y 0, layer 1) and ONE real craft: fps/actors/dropship/controller.gd set up from the game's own tuning table
## (fps/data/tuning.json + the Banshee rows, as demo.gd builds it), seated (occupied), ticked every physics frame with the real
## Inputs.command() (real key events), as demo.gd's _physics_process does. Everything in the flight path is the real code.
var tuning: Dictionary
var aircraft: Array = []
var vehicles: Array = []
var craft
var craft_ids: Array = ["banshee"]
var possession
var vitals
var player: CharacterBody3D
var paused := false
var qa_mode := false
var desert_v66 := false
var sensitivity := 0.002   # as demo.gd
var invert := false
var invert_air_v66 := false
var mouse_events := 0
var crash_events: Array = []


class Poss extends RefCounted:
	var seat = null
	var mode := "DROPSHIP"
	var message := ""
	var park := Vector3(-900, 0, -900)
	var body: Node3D = null
	func release() -> void:
		if seat != null:
			seat.occupied = false
		seat = null
		mode = "ON_FOOT"
		if body != null:
			body.global_position = park


class PlayerStandIn extends CharacterBody3D:
	var eye: Node3D
	var landing_speed := 0.0
	func _init() -> void:
		eye = Node3D.new()
		eye.name = "Eye"
		eye.position = Vector3(0, 1.6, 0)
		add_child(eye)
	func set_active(_v: bool) -> void:
		pass


class Vit extends RefCounted:
	var health := 100.0
	var deaths := 0
	var last := ""
	func damage(amount: float, reason: String) -> bool:
		health -= amount
		last = reason
		if health <= 0.0:
			deaths += 1
		print("FLYLAB vitals damage %.1f '%s' -> %.1f" % [amount, reason, health])
		return health <= 0.0
	func tick(_dt: float) -> void:
		pass
	func heal(amount = 100.0, _r = null) -> void:
		health = minf(100.0, health + float(amount))


func _ready() -> void:
	tuning = JSON.parse_string(FileAccess.get_file_as_string("res://fps/data/tuning.json"))
	tuning = load("res://fps/merge02/hangar_v572.gd").apply_parking(tuning)
	tuning = load("res://fps/v59/banshee/loader.gd").add_rows(tuning)
	var g := StaticBody3D.new()
	g.name = "Ground"
	g.collision_layer = 1
	var gs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(8000, 2, 8000)
	gs.shape = bx
	gs.position = Vector3(0, -1, 0)
	g.add_child(gs)
	add_child(g)
	Inputs.install()
	possession = Poss.new()
	vitals = Vit.new()
	player = PlayerStandIn.new()
	player.name = "PlayerStandIn"
	player.collision_layer = 0
	player.collision_mask = 0
	add_child(player)
	player.global_position = possession.park
	possession.body = player
	for id in craft_ids:
		make_craft(String(id))


func make_craft(id: String):
	var c = load("res://fps/actors/dropship/controller.gd").new()
	c.name = id
	add_child(c)
	var row: Dictionary = (tuning[id] as Dictionary).duplicate(true)
	# the cloud copy has no art for most craft: a missing model becomes an empty stand-in node; a missing collision file the controller's own boxes
	# (both printed). The Banshee's model, wrapper and collision file are in the lab tree, so it flies its real hull.
	if not ResourceLoader.exists(String(row.get("model", "res://fps/assets/models/dropship.glb"))):
		var ps := PackedScene.new()
		var n := Node3D.new()
		n.name = "ModelStandIn"
		ps.pack(n)
		ResourceSaver.save(ps, "user://flylab_standin.tscn")
		print("FLYLAB %s: model %s not in this tree: stand-in node" % [id, str(row.get("model"))])
		row["model"] = "user://flylab_standin.tscn"
	if row.has("collisionData") and not FileAccess.file_exists(String(row.collisionData)):
		print("FLYLAB %s: collision %s not in this tree: the controller's boxes" % [id, str(row.collisionData)])
		row.erase("collisionData")
	c.setup(row)
	var low := 1e9
	for p in c.gear:
		low = minf(low, (p as Vector3).y)
	if low > 1e8:
		low = 0.0
	c.global_transform = Transform3D(Basis(), Vector3(60.0 * float(craft_ids.find(id)), -low + 0.02, 0))
	c.spawn_pose = c.transform
	c.reset_physics_interpolation()
	c.stop()
	c.set_paused(false)
	aircraft.append(c)
	vehicles.append(c)
	if craft == null or not is_instance_valid(craft):
		craft = c
	print("FLYLAB craft %s gear low %.3f flight_state %s supports %d max %s dropmode %s" % [id, low, str(c.flight_state), c.support_count(), str(c.tuning.get("maximum")), str(c.get("dropmode_v65") != null)])
	return c


## a fresh world for the next arm (the lab's reset): the seat is left, EVERY craft (crashed or not) is freed and built again on its spot, the pilot is
## alive again. Returns the craft asked for.
func respawn(id: String):
	possession.release()
	for c in aircraft:
		if is_instance_valid(c):
			c.queue_free()
	aircraft.clear()
	vehicles.clear()
	craft = null
	vitals.health = 100.0
	vitals.last = ""
	player.global_position = possession.park
	var out = null
	for cid in craft_ids:
		var c = make_craft(String(cid))
		if String(cid) == id:
			out = c
	return out


func cancel_inputs() -> void:
	pass


func reset_player(_a = null, _b = null) -> void:
	print("FLYLAB reset_player called (the game would respawn the pilot here)")


func seat_player(c = null) -> void:
	if c == null:
		c = craft
	possession.seat = c
	possession.mode = "DROPSHIP"
	c.occupied = true


func _physics_process(dt: float) -> void:
	if paused:
		return
	var cmd: Dictionary = Inputs.command(false)
	for v in vehicles:
		if v != null and is_instance_valid(v):
			v.in_space = false
			v.tick(dt, cmd if possession.seat == v else {})
	if possession.seat != null and is_instance_valid(possession.seat):
		player.global_transform = possession.seat.seat_anchor.global_transform
	else:
		player.global_position = possession.park


## as demo.gd's DROPSHIP branch: the mouse turns the seated craft (the gauge's mouse moves arrive here)
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and possession != null and possession.seat != null:
		var dx: float = -event.relative.x * sensitivity
		var dy: float = -event.relative.y * sensitivity * (-1.0 if invert else 1.0)
		dy = load("res://fps/v66/bfflight/flight.gd").air_dy(self, event.relative.y, dy)
		possession.seat.request_yaw(dx)
		possession.seat.request_pitch(dy)
		mouse_events += 1
