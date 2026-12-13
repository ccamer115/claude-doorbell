extends Node3D
var game: Node
var flight_lights := true
var power_isolated := true
var consoles: Array[Dictionary] = []
var flight_lamps: Array[OmniLight3D] = []
var status_labels: Dictionary = {}
var hazard_clock := 0.0
var arc: MeshInstance3D
const FAULT := Vector3(-159,0,-46)
var fault_pos := FAULT   # V61 SHIP-A (sof_r7_v61): the r7 document's console row "fault" when r7 is on; FAULT (V60's place) when off
func setup(g: Node) -> void:
	game = g
	var LayR7 = load("res://fps/v61/r7/layout_r7.gd")   # V61 SHIP-A (sof_r7_v61): the consoles from the r7 document's rows (CHK-SHIP-A C2); the typed V60 places when OFF
	fault_pos = LayR7.console_pos("fault", FAULT)
	add_console("lights","FLIGHT DECK LIGHTING",LayR7.console_pos("lights", Vector3(-120,0,-19)),Color("70dce2"))
	add_console("medical","MEDICAL / RESTORE HEALTH",LayR7.console_pos("medical", Vector3(-119,0,-36)),Color("8ce3a1"))
	add_console("power","SERVICE CIRCUIT / ISOLATOR",LayR7.console_pos("power", Vector3(-154,0,-43)),Color("eebf73"))
	game.world.sign_text("ELECTRICAL SERVICE\nISOLATE BEFORE ENTRY",fault_pos+Vector3(0,2,-2),Color("f1bc68"))
	for side in [-1,1]:
		game.world.lines([fault_pos+Vector3(side*3,0.06,-3),fault_pos+Vector3(side*3,0.06,3)],Color("f5b761"),self)
	arc = MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.15,1.4,1.4)
	arc.mesh = mesh
	arc.material_override = game.world.material(Color("77ddff"),true)
	add_child(arc)
	arc.position = fault_pos+Vector3.UP*0.7
	arc.visible = false
	refresh()
func add_console(id: String, text: String, p: Vector3, color: Color) -> void:
	var cbody = game.world.box_body(p+Vector3.UP*0.6,Vector3(1.3,1.2,0.65),Color("253e49"))
	if cbody is Node:
		cbody.set_meta("game_object", "ship_systems console")   # V61 SHIP-A: a game object, not a box patch (gauge NOBOX-SCENE)
	var screen := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.1,0.4,0.06)
	screen.mesh = mesh
	screen.material_override = game.world.material(color,true)
	add_child(screen)
	screen.position = p+Vector3(0,1.1,0.36)
	var label := Label3D.new()
	label.text = text
	label.font_size = 36
	label.pixel_size = 0.008
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = color
	add_child(label)
	label.position = p+Vector3.UP*2
	consoles.append({"id":id,"text":text,"position":p})
	status_labels[id] = label
## V58 REQ1 (req_terminal_v58): a console whose prop its owner draws (fps/v58/req/req.gd: Astra's unsc_terminal): no box, screen or label here; the same prompt and E path.
func add_prop_console(id: String, text: String, p: Vector3, reach := 2.8, exclude: Array[RID] = []) -> void:
	consoles.append({"id":id,"text":text,"position":p,"reach":reach,"exclude":exclude})
func nearby() -> Dictionary:
	if game.possession.mode!="ON_FOOT":
		return {}
	for c in consoles:
		if game.player.position.distance_to(c.position)<float(c.get("reach",2.8)):   # V58 REQ1: + a console's own reach
			var q := PhysicsRayQueryParameters3D.create(game.player.eye.global_position,c.position+Vector3.UP*1.7,1)
			if c.has("exclude"):   # V58 REQ1: a prop console's own collider does not hide it
				q.exclude = c.exclude
			if get_world_3d().direct_space_state.intersect_ray(q).is_empty():
				return c
	return {}
func use() -> bool:
	var c := nearby()
	if c.is_empty() or game.paused:
		return false
	match c.id:
		"lights":
			flight_lights = not flight_lights
			game.possession.message = "Flight deck: "+("work lighting" if flight_lights else "standby lighting")
		"medical":
			game.vitals.heal()
			game.possession.message = "Medical station · health restored"
		"power":
			power_isolated = not power_isolated
			game.possession.message = "Service circuit "+("ISOLATED / safe" if power_isolated else "LIVE / keep clear of marked fault")
		"req":   # V58 REQ1: the requisition terminal (fps/v58/req/req.gd)
			var rq = game.get_node_or_null("ReqV58")
			if rq != null:
				rq.open_from("console")
			return true
	refresh()
	return true
func refresh() -> void:
	for light in flight_lamps:
		light.light_energy = 2.4 if flight_lights else 0.25
	status_labels.lights.text = "FLIGHT DECK / "+("WORK LIGHTS" if flight_lights else "STANDBY")+"\nE · switch lighting"
	status_labels.power.text = "SERVICE CIRCUIT / "+("ISOLATED" if power_isolated else "LIVE — HAZARD")+"\nE · isolate / energize"
	arc.visible = not power_isolated
func tick(dt: float) -> void:
	hazard_clock = maxf(0,hazard_clock-dt)
	if not power_isolated and game.possession.mode=="ON_FOOT" and game.player.position.distance_to(fault_pos)<2.5 and hazard_clock==0:
		preload("res://fps/combat/damage.gd").player_hit(game, 15, "Electrical discharge", "foot", "burn")   # Step 6f-2
		hazard_clock = 1
