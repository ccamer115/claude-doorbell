extends RefCounted
## LITKEY (13 Dec 2026, ship-death hitch lane; Costa: hitches and brief pauses when Amalgam ships die and blow up, PC + laptop).
##
## Cause, measured with a shader-build counter on a real Cicada death (cloud, Mesa dump, main 3369a934): the frame of the first flame builds 6 shader
## programs and the frame of the first wreck builds 5, inside draw, on the main thread. In the Compatibility renderer a shader's programs are built the
## first time it is drawn (about 4 default ones plus the one really used), every launch (the shader cache is off: it doubled the load time). Two shaders
## were never drawn before a craft died:
##   1. the damage FIRE batch (fps/v68/vehsmoke/vehsmoke.gd); its smoke twin warmed itself in its first 4 ticks, but that is early in the load, before
##      the desert's light and sky are final, so even the smoke's play program was built on the first real flame;
##   2. the wreck's hull-darken pass (fps/v66/ffx02/hull.gd DARK_CODE), made on the first crumpled or sooted merged hull.
## The program also depends on whether any omni light touches the object in that frame (a second program per shader), so each is drawn here both ways.
##
## Fix: warm_death() is called by WfxWarm's _bury69 at load end (behind the load screen, 25 m under the sand in view) and draws both shaders, lit and
## unlit; rearm() runs the smoke + fire warm again once the warm lights are gone. Nothing is visible: the darken quads throw their triangles away, the
## smoke and fire warm instances are 5 cm, black / 0.4 % alpha. No switch.

## Returns the nodes for the caller to free (WfxWarm frees its buried69 list after 3 s; the shaders are static, so the built programs stay).
static func warm_death(game: Node, at: Vector3, side: Vector3) -> Array:
	var out: Array = []
	if DisplayServer.get_name() == "headless":
		return out
	var Hull = load("res://fps/v66/ffx02/hull.gd")
	if Hull.dark_on():
		var img := Image.create(1, 1, false, Image.FORMAT_R8)
		img.fill(Color(1, 1, 1))   # 1.0 = untouched: the pass throws every triangle away, nothing is drawn
		var mat := ShaderMaterial.new()
		mat.shader = Hull.dark_shader()
		mat.set_shader_parameter("ffx02_dark", ImageTexture.create_from_image(img))
		for lit in [true, false]:
			var q := MeshInstance3D.new()
			q.name = "LitKeyWarmDark%s" % ("Lit" if lit else "Unlit")
			q.mesh = QuadMesh.new()
			q.material_override = mat
			q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			game.add_child(q)
			q.global_position = at + side * (30.0 if lit else -30.0) + Vector3.UP * 2.0   # either side of the warm blast, outside its own light (19 m)
			out.append(q)
			if lit:
				var lamp := OmniLight3D.new()   # black, zero energy: adds nothing, but the quad draws with the "omni light on it" program, as beside a blast
				lamp.name = "LitKeyWarmLamp"
				lamp.omni_range = 6.0
				lamp.light_energy = 0.0
				lamp.light_color = Color(0, 0, 0)
				lamp.shadow_enabled = false
				game.add_child(lamp)
				lamp.global_position = q.global_position + Vector3.UP
				out.append(lamp)
		print("LITKEY: hull-darken pass drawn under the sand in view (lit + unlit)")
	rearm(game)   # now: with the warm lights in view (the batches' boxes span the map, so any omni light in view counts as on them)
	return out


## The damage smoke and fire batches run their 4-tick warm again (WfxWarm calls this a second time when the warm lights are freed: the unlit programs).
static func rearm(game: Node) -> void:
	var fx = game.get("fx")
	var smoke: Node = (fx as Node).get_node_or_null("VehSmokeV68") if fx is Node else null
	if smoke != null and "warm" in smoke and "fire_warm_left" in smoke:
		smoke.warm = 4
		smoke.fire_warm_left = 4
		print("LITKEY: damage smoke and fire batches warm again (load end)")
