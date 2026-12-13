# gpt-6.3-astra | Reasoning: high
extends RefCounted

const FILE := "res://data/v70/fbvisual.json"
const PILOT := ["unsc_fb_air_pad_R3b.glb", "unsc_fb_vehicle_depot_R2.glb", "unsc_fb_command_R3.glb", "unsc_gate_titanium_R4.glb", "CTR_01_intact.glb", "CTR_01_far.glb"]
static var config: Dictionary = {}

static func enabled() -> bool:
	if config.is_empty():
		var data = JSON.parse_string(FileAccess.get_file_as_string(FILE)) if FileAccess.file_exists(FILE) else null
		config = data if data is Dictionary else {"fbvisual_v70": false}
	return config.get("fbvisual_v70", false) == true

static func asset(path: String) -> String:
	if path.get_file() in PILOT and enabled():
		var candidate := path.get_basename() + "_V2.glb"
		if ResourceLoader.exists(candidate):
			return candidate
		push_warning("FBV-01 missing " + candidate)
	return path

static func finish(node: Node3D) -> void:
	if not enabled():
		return
	var c := Color.from_string(String(config.get("accent", "#0F7F7A")), Color("#0F7F7A"))
	for part in node.find_children("*", "MeshInstance3D", true, false):
		var mi := part as MeshInstance3D
		if mi.mesh == null:
			continue
		for j in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(j) as StandardMaterial3D
			if mat == null:
				continue
			if mat.resource_name in ["MAD_ACCENT", "MAD_ACCENT_EMISSION"]:
				mat.albedo_color = c
				if mat.resource_name == "MAD_ACCENT_EMISSION":
					mat.emission_enabled = true
					mat.emission = c
					mat.emission_energy_multiplier = 1.48

static func court(node: Node3D) -> void:
	if not enabled():
		return
	finish(node)
	for p in [Vector3(-14.1, 3.08, 8.0), Vector3(-17.5, 4.75, 0.2), Vector3(-17.5, 8.75, 0.2), Vector3(-17.5, 6.9, 5.95), Vector3(-17.5, 10.9, 5.95), Vector3(-17.5, 14.9, 5.95), Vector3(14, 3.2, -4), Vector3(-8.9, 3, 16.7), Vector3(0, 6.1, 20.35), Vector3(0, 6.1, -20.35)]:
		var lamp := OmniLight3D.new()
		lamp.name = "FBV_Worklight_" + str(node.get_child_count())
		lamp.light_color = Color("#FFE1B8")
		lamp.omni_range = 5.8 if p.x != 0 else 7.0
		lamp.light_energy = 3.1
		lamp.shadow_enabled = false
		lamp.distance_fade_enabled = true
		lamp.distance_fade_begin = 42.0
		lamp.distance_fade_length = 20.0
		node.add_child(lamp)
		lamp.position = p


# gpt-6.3-astra | Reasoning: high
# These resources also appear in the self-contained exchange GLBs.
# The live scene holds one material per shared role across all three buildings.
static var family_materials: Dictionary = {}
static func family(node: Node3D) -> void:
	if not enabled() or node.name not in [&"B_air_pad", &"B_vehicle_depot", &"B_firebase_command"]:
		return
	for part in node.find_children("*","MeshInstance3D",true,false):
		var mi := part as MeshInstance3D
		if mi.mesh == null or not (mi.mesh is ArrayMesh):
			continue
		for j in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(j) as StandardMaterial3D
			if mat == null:
				continue
			var key := mat.resource_name
			if key not in ["MAD_FIELD_02", "MAD_LETTERS_02", "MAD_APRON_02"]:
				continue
			if not family_materials.has(key):
				if key == "MAD_FIELD_02":
					var norm := load("res://fps/v70/fbvisual/normal.res") as Texture2D
					var pack := load("res://fps/v70/fbvisual/orm.res") as Texture2D
					if norm != null:
						mat.normal_texture = norm
					if pack != null:
						mat.roughness_texture = pack
						mat.metallic_texture = pack
				family_materials[key] = mat
			(mi.mesh as ArrayMesh).surface_set_material(j, family_materials[key])
			if mi.get_surface_override_material(j) != null:
				mi.set_surface_override_material(j, family_materials[key])
	if node.name == &"B_firebase_command":
		court(node)
		return
	finish(node)
	var pts := [Vector3(28.50,22.23,23.26),Vector3(28.43,22.80,20.77),Vector3(25.70,22.68,18.2)] if node.name == &"B_air_pad" else [Vector3(11.78,3.53,18.10),Vector3(11.8,3.73,15.87),Vector3(14.76,3.70,11.9),Vector3(2.5,5.13,14.2)]
	for pt in pts:
		var light := OmniLight3D.new()
		light.name = "FBV_Arrivals_" + str(node.get_child_count())
		light.light_color = Color("#FFE3BF")
		light.light_energy = 3.75
		light.omni_range = 5.25
		light.shadow_enabled = false
		light.distance_fade_enabled = true
		light.distance_fade_begin = 37.0
		light.distance_fade_length = 21.0
		node.add_child(light)
		light.position = pt
