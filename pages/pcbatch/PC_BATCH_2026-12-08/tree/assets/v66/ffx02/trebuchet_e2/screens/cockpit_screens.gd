extends Node
## Trebuchet E2 cockpit screens (Claude 2): puts the live picture on the model's COCKPIT_SCREENS mesh and feeds it every frame.
##
##   var screens := preload("res://assets/v66/ffx02/trebuchet_e2/screens/cockpit_screens.gd").new()
##   craft.add_child(screens)
##   screens.bind(model_root)                      # model_root = the node the Trebuchet GLB was instanced as
##   screens.set_state({"salvo_ready_in": 0.0, "salvo_reload_s": 3.5, "missiles_fired": 4, "bays_open": 1.0, "rounds_fired": 126, "gun_rate": 7.0,
##                      "hull": 0.9, "ENGINE_L": 1.0, "ENGINE_R": 1.0, "gear": 1.0, "ramp": 0.0})    # whenever they change
##
## WEAPONS (Claude1 default ruling, review 6231586552, 23:42Z 7 Dec 2026). The Trebuchet's launcher and gun have NO magazine and NO heat, so none is shown:
##   rockets  =  the salvo clock: READY, or the seconds left with a reload bar (salvo_ready_in, salvo_reload_s), missiles fired, bays open or shut
##   gun      =  rounds fired this sortie (rounds_fired) and a RATE bar: rounds in the last second against the gun's own rate (gun_rate)
## The magazine and heat slots are still there: a craft that gives rockets / rockets_max, gun_ammo / gun_ammo_max or gun_heat gets the
## count, the cells, the bar and the HEAT row, and they win over the salvo clock and the fired count.
##
## SIDES (Claude1 ruling, review 6231142548, 23:01Z 7 Dec 2026). The displays are labelled by SEAT, the game's part names are not:
##   display ENG L  =  the pilot's LEFT hand   =  model +X  =  the game's damage row ENGINE_R
##   display ENG R  =  the pilot's RIGHT hand  =  model -X  =  the game's damage row ENGINE_L
## Give the game's rows under their own names (ENGINE_L, ENGINE_R) and this script does the swap (GAME_ROW_TO_SEAT below).
## The seat-side keys engine_l / engine_r are taken as they are (engine_l = the pilot's left) and win if both are given.
##
## UNITS. Speed in m/s and height in m, as the aircraft cockpit HUD shows them. Heading 000 = north = world -Z, 090 = east = world +X,
## the same north as the desert map and the tac map.
##
## SWITCH. Bind this behind the Trebuchet E2 switch set, together with the model: switch off = the old craft and no driver.
##
## Pitch, bank, heading, speed, climb, height, hover or flight and the chin gun's direction are read from the model itself.
## Anything the game does not give stays "not known": the display shows dashes or an empty bar, or leaves the word out, never an invented number.
## The gear and ramp words are drawn only when the game gives gear and ramp (ramp 0 shut .. 1 open; the word blinks while the ramp travels).
## Without this script the mesh is clear and the lit marks under it show, as before.

const SHADER_FILE := "cockpit_screens.gdshader"          # beside this script

@export var speed_scale := 1.0        ## metres a second to the number shown. 1.0 = m/s, which is what the label (M/S) and the aircraft HUD say: leave it

const GAME_ROW_TO_SEAT := {"ENGINE_R": "engine_l", "ENGINE_L": "engine_r"}     ## the game's damage row -> the display side (see SIDES above): ENGINE_R is on the pilot's LEFT
@export var north_deg := 0.0          ## heading shown when the nose points along world -Z (east = +X)
@export var ground_y := 0.0           ## height shown = the craft's height above this, unless the state gives "altitude"
@export var brightness := 1.0
@export var frozen := false           ## test only: stop feeding the screens (the gate's control)

var model: Node3D
var mesh: MeshInstance3D
var material: ShaderMaterial
var state: Dictionary = {}            ## from the game: salvo_ready_in, salvo_reload_s, missiles_fired, bays_open, rounds_fired, gun_rate, hull, ENGINE_L, ENGINE_R (or seat-side engine_l, engine_r), gear, ramp; a craft with a magazine or heat: rockets, rockets_max, gun_ammo, gun_ammo_max, gun_heat; optional gun_activity, speed, vertical_speed, altitude, mode
var sent: Dictionary = {}             ## what the shader was last given (for checks)

var _last_pos := Vector3.ZERO
var _vel := Vector3.ZERO
var _have_pos := false
var _clock := 0.0
var _fan: Node3D
var _gun: Node3D

const GUN_WINDOW_S := 1.0             ## the RATE bar looks at the rounds fired in this many seconds
var _shots: Array = []                ## [clock, rounds fired] samples of the last GUN_WINDOW_S
var _rate_bar := -1.0                 ## 0..1, -1 = not known

func bind(model_root: Node3D, shader: Shader = null) -> bool:
	model = model_root
	mesh = model_root.find_child("COCKPIT_SCREENS", true, false) as MeshInstance3D
	if mesh == null or mesh.mesh == null:
		return false                                     # the middle and far detail files carry no screens
	if shader == null:
		var path: String = (get_script() as Script).resource_path.get_base_dir().path_join(SHADER_FILE)
		shader = load(path) as Shader
		if shader == null:
			shader = Shader.new(); shader.code = FileAccess.get_file_as_string(path)
	material = ShaderMaterial.new(); material.shader = shader
	mesh.set_surface_override_material(0, material)
	_fan = model_root.find_child("FAN_DOOR_L0_B", true, false) as Node3D
	_gun = model_root.find_child("PITCH_CHIN", true, false) as Node3D
	_have_pos = false; _vel = Vector3.ZERO
	push()
	return true

func unbind() -> void:
	if mesh != null: mesh.set_surface_override_material(0, null)
	material = null

func set_state(d: Dictionary) -> void:
	state.merge(d, true)

func _process(delta: float) -> void:
	_clock += delta
	if mesh == null: return
	var p := mesh.global_position                         # speed and climb from how far the craft moved, smoothed over about 0.15 s
	if _have_pos and delta > 0.0: _vel = _vel.lerp((p - _last_pos) / delta, 1.0 - exp(-delta / 0.15))
	_last_pos = p; _have_pos = true
	_gun_rate_bar(delta)
	if material != null and not frozen: push()

## the RATE bar: rounds fired in the last GUN_WINDOW_S against what the gun can fire in that time (gun_rate), lightly smoothed. It is measured here,
## from the game's own rounds-fired count, because the gun has no heat to show. Not known (-1) until the game gives both rounds_fired and gun_rate
func _gun_rate_bar(delta: float) -> void:
	var rate := _num("gun_rate", -1.0); var n := _num("rounds_fired", -1.0)
	if rate <= 0.0 or n < 0.0:
		_shots.clear(); _rate_bar = -1.0
		return
	if not _shots.is_empty() and n < float(_shots[-1][1]): _shots.clear()             # the count went back (a new craft): start again
	_shots.append([_clock, n])
	while _shots.size() > 1 and float(_shots[1][0]) <= _clock - GUN_WINDOW_S: _shots.pop_front()
	var raw := clampf((n - float(_shots[0][1])) / (rate * GUN_WINDOW_S), 0.0, 1.0)
	_rate_bar = raw if _rate_bar < 0.0 else lerpf(_rate_bar, raw, 1.0 - exp(-delta / 0.12))

## pitch, bank and heading in degrees from the model's own axes (nose +Z, up +Y, the pilot's right -X), however the game mounts it
func attitude() -> Vector3:
	var b := mesh.global_transform.basis.orthonormalized()
	var fwd := b.z; var up := b.y
	var pitch := rad_to_deg(asin(clampf(fwd.y, -1.0, 1.0)))
	var heading := fposmod(rad_to_deg(atan2(fwd.x, -fwd.z)) + north_deg, 360.0)
	var flat := fwd.cross(Vector3.UP)                    # level, toward the pilot's right
	var bank := 0.0
	if flat.length() > 1e-4:
		flat = flat.normalized()
		bank = rad_to_deg(atan2(up.dot(flat), up.dot(flat.cross(fwd))))      # right wing down = +
	return Vector3(pitch, bank, heading)

func _num(key: String, fallback: float) -> float:
	return float(state[key]) if state.has(key) and state[key] != null else fallback

## one engine bar by SEAT side ("engine_l" = the pilot's left). The seat-side key wins; otherwise the game's damage row for that side is used:
## engine_l <- ENGINE_R and engine_r <- ENGINE_L, because the game's "L" names sit on the pilot's right. -1 = not known (dashes)
func _engine(seat_key: String) -> float:
	if state.has(seat_key) and state[seat_key] != null: return float(state[seat_key])
	for row in GAME_ROW_TO_SEAT:
		if GAME_ROW_TO_SEAT[row] == seat_key: return _num(row, -1.0)
	return -1.0

func push() -> void:
	if material == null or mesh == null: return
	var a := attitude()
	var climb := _num("vertical_speed", _vel.y)
	var speed := _num("speed", _vel.length()) * speed_scale
	var height := _num("altitude", mesh.global_position.y - ground_y)
	var mode := _num("mode", -1.0)                        # 0 hover .. 1 flight
	if mode < 0.0:
		mode = 1.0 - clampf(absf(_fan.rotation.z) / deg_to_rad(96.0), 0.0, 1.0) if _fan != null else 1.0
	var gun := Vector3(0.0, 0.0, -1.0)
	if _gun != null:
		var d: Vector3 = (mesh.global_transform.basis.orthonormalized().inverse() * _gun.global_transform.basis.orthonormalized()).z
		gun = Vector3(rad_to_deg(atan2(-d.x, d.z)), rad_to_deg(asin(clampf(d.y, -1.0, 1.0))), 1.0)
	var rate_bar := _num("gun_activity", _rate_bar)
	if rate_bar < 0.0 and state.get("rounds_fired") != null and _num("gun_rate", -1.0) > 0.0: rate_bar = 0.0     # known, nothing fired in the window yet
	sent = {
		"att": Vector4(a.x, a.y, a.z, climb),
		"mov": Vector4(speed, maxf(height, 0.0), mode, _num("gear", -1.0)),
		"wpn": Vector4(_num("rockets", -1.0), _num("rockets_max", -1.0), _num("gun_ammo", -1.0), _num("gun_ammo_max", -1.0)),          # magazine slots: -1 on the Trebuchet
		"salvo": Vector4(maxf(_num("salvo_ready_in", -1.0), -1.0), _num("salvo_reload_s", -1.0), _num("missiles_fired", -1.0), _num("bays_open", -1.0)),
		"fired": Vector4(_num("rounds_fired", -1.0), clampf(rate_bar, -1.0, 1.0), -1.0, -1.0),
		"sys": Vector4(_num("gun_heat", -1.0), _num("hull", -1.0), _engine("engine_l"), _engine("engine_r")),    # z = ENG L = the pilot's left = the game's ENGINE_R
		"tur": Vector4(gun.x, gun.y, gun.z, _num("ramp", -1.0)),
		"clock": _clock, "brightness": brightness}
	for k in sent: material.set_shader_parameter(k, sent[k])
