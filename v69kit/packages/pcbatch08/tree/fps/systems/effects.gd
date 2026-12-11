extends Node3D
# Presentation only. Textures are byte-bound RTS V56 assets; transforms and hits
# come from the FPS actors/combat. Nothing here resolves damage or advances flight.
const MAX_PARTICLES := 1100
const MAX_MARKS := 28
const MAX_LIGHTS := 8
const BATCH_CAP := 1100
const V58 := preload("res://fps/v58/loader.gd")   # V58 WORLD
const WfxImpact := preload("res://fps/v64/wfx/impact3d.gd")   # V64 WFX (impact3d_v64): 3D puffs, soft cards, projected decals
const HitFxV60 := preload("res://fps/v60/shots/hitfx.gd")   # V60 SHOTS (hitfx_v60): a bullet hit is Astra's 3D carrier and mark, no camera-facing card, no smoke
var game: Node3D
var particles: Array[Dictionary] = []
var marks: Array[Dictionary] = []
var engines: Array[Dictionary] = []
var beams: Array[Dictionary] = []
var recoils: Array[Dictionary] = []
var registration := {}
var lights: Array[Dictionary] = []
var batches := {}
var textures := {}
var materials := {}
var history := {}
var time := 0.0
var serial := 0
var quality := 1
var fault_no_trails := false
var shutting_down := false
# J-20261128-41 (S-10, no flat bullets): the aircraft main guns' bolts (Banshee, Sabre, Longsword...) drew a sprite trail of camera-facing cards
# (cov_engine 18 m / pd_muzzle 8 m) plus a card at the head, and their muzzles a crossed-plane flash: from behind both read as flat discs / a '+'.
# Now: one velocity-aligned streak per bolt and a streak muzzle flash (wfx01/streak, one draw call). REACH_UNFLAT_J41=off = the old look.
const Streak := preload("res://wfx01/streak/streak_batch.gd")
var unflat := false
var streaks: Node3D
var unflat_flashes: Array[Dictionary] = []
const Rounds := preload("res://wfx01/streak/round_batch.gd")
var rounds: Node3D   # J-20261128-60 round 2: plasma bolts as comets
# J-20261128-50 (aircraft weapon FX audit): UNSC craft guns as orange tracers; the missile's exhaust, launch flash and smoke trail without crossed planes or
# camera-facing cards; a big round's contact as spark streaks; hitscan box bolts as streaks (tracer_j50). REACH_UNFLAT_J50=off = the look before J-50.
const J50Fx := preload("res://wfx01/streak/j50_fx.gd")
var j50 := false
var j50_fence := false   # J-50 FENCE (2 Dec, Claude1 06:04Z): J-50 on while the shared streak look (unflat) is off: only the UNSC craft gun and the missile take the streak path
var j50_craft_hit := false   # J-50 FENCE: combat.gd sets it for the contact of a UNSC craft round
var j50_hits: Array[Dictionary] = []
var j50_tracers: Array[Dictionary] = []
var j50_launches: Array[Dictionary] = []
var counters := {"muzzles":0,"impacts":0,"nukes":0,"smoke":0,"trailSamples":0,"teleportBreaks":0,"peakParticles":0,"peakLights":0,"dropped":0}
# Initial fitted engine sockets in unchanged R19 model coordinates, metres.
const SOCKETS := {"longsword":[[-11.6645,4.052,11.1],[11.6645,4.052,11.1]],"seraph":[[0,3.679,2.45]],"sabre":[[-1.85,2.4,11.8],[1.85,2.4,11.8],[-7.65,2.5,8.9],[7.65,2.5,8.9]],"pelican":[[-9.5,3.39,-2.59],[-9.5,3.39,2.975],[9.5,3.39,-2.59],[9.5,3.39,2.975]]}

## V58 WORLD (sabre_trailpos_v58, R-P572-6): the Sabre's trails start at the Sins model's own two engine nozzles (data/v58/world.json values.sabre_exhaust_m,
## read from the mesh by tools/models3d/sabre_exhaust.py), not at the four sockets cut for the old Avorion model. Only while the Sins Sabre is the craft's model.
func sockets_for(craft: Node) -> Array:
	if load("res://fps/v66/lance/bind.gd").is_lance(craft):   # V66 LANCE (lance_air01_v66): the Round 3 art's four FX_THRUST sockets ([] while its own engine study draws them)
		return load("res://fps/v66/lance/bind.gd").sockets(craft)
	if craft.actor_id=="sabre" and V58.flag("sabre_trailpos_v58") and load("res://client/merge02/sins_v572.gd").on():
		var rows = V58.value("world","sabre_exhaust_m",null)
		if rows is Array and not (rows as Array).is_empty():
			return rows
	if load("res://fps/v59/banshee/loader.gd").is_banshee(String(craft.actor_id)):   # V59 BANSHEE1 (FILL-4): the Banshees' trail sockets are data (data/v59/banshee.json craft.*.engine_sockets)
		var banshee_sockets: Array = load("res://fps/v59/banshee/loader.gd").sockets(String(craft.actor_id))
		var sit61: float = load("res://fps/v61/look2/loader.gd").sit_drop_for(String(craft.actor_id))   # V61 LOOK2 (bansheesit_v61): the model sits lower, its trail sockets go with it
		if sit61 > 0.0:
			var lowered: Array = []
			for s61 in banshee_sockets:
				lowered.append([float(s61[0]), float(s61[1]) - sit61, float(s61[2])])
			return lowered
		return banshee_sockets
	if not load("res://fps/v66/vehsweep/pelican.gd").sockets(craft).is_empty():   # V66 VEHSWEEP (vehsweep_pelican_v66): the D77 Pelican's own FX_THRUST markers
		return load("res://fps/v66/vehsweep/pelican.gd").sockets(craft)
	if load("res://fps/v66/craftw1/loader.gd").is_pkg(String(craft.actor_id)):   # V66 CRAFTW1 (craftw1_v66): a package craft's trail sockets are its FX_THRUST_ markers
		return load("res://fps/v66/craftw1/loader.gd").sockets(String(craft.actor_id))
	return SOCKETS[craft.actor_id]

## Astra's D06-T2 trail (assets/candidates/astra/d06_t2/trail_mesh.gd, her middle/middle 1.00/1.00): the Longsword, the Seraph and the Pelican. The Sabre keeps the
## smoke Costa liked (R-P572-6) and the Spirit is not a flown craft here. Colours, radii and lifetimes are her handoff table (D06_T2_HANDOFF.md, Stage 1, not approved).
const ASTRA_TRAILS := {
	"longsword":{"edge":"cb5012","hot":"ffe39b","tex":"halo","radius":0.55,"life":0.52},
	"seraph":{"edge":"4296ff","hot":"c5f1ff","tex":"sw","radius":0.42,"life":0.312},
	"pelican":{"edge":"cb5012","hot":"ffe39b","tex":"halo","radius":0.34,"life":0.45}}
func astra_trail(actor_id: String) -> Node3D:
	if load("res://fps/v66/vehsweep/loader.gd").flag("vehsweep_trail_v66") and (load("res://fps/v66/vehsweep/loader.gd").table("trail").get("sabre_style", []) as Array).has(actor_id):   # V66 VEHSWEEP (vehsweep_trail_v66, Costa 29 Nov): the Sabre's trail, not the D06-T2 beams
		return null
	if not ASTRA_TRAILS.has(actor_id) or not V58.flag("astra_trails3d_v58"):
		return null
	var row: Dictionary = ASTRA_TRAILS[actor_id]
	var t: Node3D = load("res://assets/candidates/astra/d06_t2/trail_mesh.gd").new()
	t.top_level=true
	add_child(t)
	t.configure(String(row.edge),String(row.hot),float(row.radius),float(row.life),load("res://assets/candidates/astra/d06_t2/"+String(row.tex)+".png") as Texture2D)
	return t

func setup(g: Node3D) -> void:
	game = g
	name = "RTSEffects3D"
	registration=JSON.parse_string(FileAccess.get_file_as_string("res://fps/data/fx_rts.json"))
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	fault_no_trails = "--fx-control-no-trail" in OS.get_cmdline_user_args()
	unflat = Streak.on()
	if unflat:
		streaks = Streak.new(64)
		add_child(streaks)
		if Streak.r2():
			rounds = Rounds.new()
			add_child(rounds)
	j50 = unflat and rounds != null and J50Fx.on()
	j50_fence = not unflat and Streak.j50_fenced()   # J-50 FENCE: its own batches; unflat stays false, so every shared branch below is as before J-50
	if j50_fence:
		streaks = Streak.new(64)
		add_child(streaks)
		rounds = Rounds.new()
		add_child(rounds)
		j50 = J50Fx.on()
	for id in ["unsc_engine","cov_engine","pd_muzzle","plasma_muzzle","nuke_flash","nuke_fireball","nuke_shockwave","nuke_afterglow","nuke_exhaust","nuke_launch","smoke","impact","far_glow"]:
		textures[id] = load("res://fps/assets/fx/rts/"+id+".png")
	for id in ["smoke","impact","pd_muzzle","plasma_muzzle","nuke_flash","nuke_fireball","nuke_shockwave","nuke_afterglow","far_glow","cov_engine"]:
		make_batch(id,id!="smoke")
	if WfxImpact.on():
		WfxImpact.prewarm(self)   # V64 WFX: the puff and decal shaders compile as the world appears, not at the first big impact
	if HitFxV60.on():
		HitFxV60.prewarm()   # V60 SHOTS: the carriers' models are parsed here, not at the first hit of a fight
	for craft in game.aircraft:
		for row in sockets_for(craft):
			var holder := Node3D.new()
			add_child(holder)
			var id: String = "cov_engine" if craft.actor_id=="seraph" else "unsc_engine"
			var plume := MeshInstance3D.new()
			plume.mesh = crossed_plume(id)
			plume.material_override = plume_material(id)
			plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			holder.add_child(plume)
			var eng := {"craft":craft,"socket":Vector3(row[0],row[1],row[2]),"holder":holder,"plume":plume,"burn":0.0,"id":id}
			var EG = load("res://fps/v68/engglow/engglow.gd")   # V68 ENGGLOW (engglow_sockets_v68): the plume rides the model's own nozzle node (off: the rest point on the body)
			EG.register(craft, holder, Vector3(0, 0, 1), "effects")
			if EG.on():
				var sock: Node3D = EG.socket(craft, eng.socket)
				if sock != null:
					eng["sock"] = sock
					eng["rel"] = sock.global_basis.orthonormalized().inverse() * craft.global_basis.orthonormalized()   # the plume's rest turn in the node's frame
					if EG.socket_z(craft):
						eng["rel"] = Basis.IDENTITY   # ENGSOCK_3CRAFT: this node's own +Z is the exhaust (the Falcon's nacelles), so the plume points along it
			var astra := astra_trail(craft.actor_id)   # V58 WORLD (astra_trails3d_v58): Astra's D06-T2 3D trail, a candidate (R-P572-50)
			if astra!=null:
				eng["trail"]=astra
			engines.append(eng)
	for i in range(MAX_LIGHTS):
		var light := OmniLight3D.new()
		light.shadow_enabled = false
		light.light_energy = 0
		add_child(light)
		lights.append({"node":light,"left":0.0,"life":0.0,"energy":0.0})

func shader_material(id: String,additive: bool) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, BLEND;
uniform sampler2D source_tex : source_color, filter_linear_mipmap;
uniform vec4 region = vec4(0,0,1,1);
void fragment(){ vec4 t=texture(source_tex,region.xy+UV*region.zw); ALBEDO=t.rgb*COLOR.rgb; ALPHA=t.a*COLOR.a; }
""".replace("BLEND","blend_add" if additive else "blend_mix")
	if WfxImpact.on():   # V64 WFX (impact3d_v64): the same card, soft where it meets a surface (proximity fade from the depth buffer)
		shader.code = WfxImpact.soft_card_code(additive)
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("source_tex",textures[id])
	var rect: Array = registration[id].uv
	mat.set_shader_parameter("region",Vector4(rect[0],rect[1],rect[2],rect[3]))
	return mat

func make_batch(id: String,additive: bool) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(float(registration[id].aspect),1)
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = quad
	multimesh.instance_count = BATCH_CAP
	multimesh.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = multimesh
	node.material_override = shader_material(id,additive)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-8000,-6000,-8000),Vector3(16000,12000,16000))
	add_child(node)
	batches[id] = node

func crossed_plume(id: String) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var uv := PackedVector2Array()
	var pivot: Array = registration[id].pivot
	for axis in [0,1]:
		var a := Vector3(-float(pivot[0]),0,-float(pivot[1])) if axis==0 else Vector3(0,-float(pivot[0]),-float(pivot[1]))
		var b: Vector3 = a+(Vector3.RIGHT if axis==0 else Vector3.UP)
		for pair in [[a,Vector2(0,0)],[b,Vector2(1,0)],[b+Vector3.BACK,Vector2(1,1)],[a,Vector2(0,0)],[b+Vector3.BACK,Vector2(1,1)],[a+Vector3.BACK,Vector2(0,1)]]:
			vertices.append(pair[0]);uv.append(pair[1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

func plume_material(id: String) -> ShaderMaterial:
	if materials.has(id):return materials[id]
	var shader := Shader.new()
	shader.code = """shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
uniform sampler2D source_tex : source_color, filter_linear_mipmap;
uniform vec4 region = vec4(0,0,1,1);
uniform float clock=0.0;
uniform float gain=1.0;
void fragment(){vec2 q=UV; q.x+=sin(q.y*19.0-clock*13.0)*0.008*q.y;
vec4 t=texture(source_tex,region.xy+q*region.zw);float f=0.92+0.08*sin(clock*21.0+q.y*28.0);
ALBEDO=t.rgb*gain*f; ALPHA=t.a*0.85;}
"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("source_tex",textures[id])
	var rect: Array = registration[id].uv
	mat.set_shader_parameter("region",Vector4(rect[0],rect[1],rect[2],rect[3]))
	materials[id] = mat
	return mat

func stamp(id: String,p: Vector3,size: float,life: float,color := Color.WHITE,velocity := Vector3.ZERO,growth := 1.0,spin := 0.0,follow: Node3D = null) -> void:
	if shutting_down or not p.is_finite() or size<=0 or life<=0:return
	if particles.size()>=MAX_PARTICLES:
		particles.pop_front();counters.dropped+=1
	serial += 1
	particles.append({"id":id,"p":p,"size":size,"life":life,"left":life,"color":color,"velocity":velocity,"growth":growth,"spin":spin,"follow":follow,"phase":float(serial)*2.399963,"direction":Vector3.ZERO})
	counters.peakParticles = maxi(counters.peakParticles,particles.size())
	if id=="smoke":counters.smoke+=1

func flash_light(p: Vector3,color: Color,range_m: float,energy: float,life: float) -> void:
	var selected: Dictionary = lights[0]
	for item in lights:
		if item.left<selected.left:selected=item
	selected.node.global_position = p
	selected.node.light_color = color
	selected.node.omni_range = range_m
	selected.energy = energy
	selected.life = life
	selected.left = life

func muzzle(pose: Transform3D,kind: String,follow: Node3D = null) -> void:
	counters.muzzles += 1
	var nuclear := kind=="nuke"
	var plasma := kind=="plasma"
	var rifle := kind=="rifle"
	var size := 1.0 if rifle else 16.0 if nuclear else 9.0 if plasma else 6.0
	var life := 0.065 if rifle else 0.18 if nuclear else 0.12 if plasma else 0.08
	var id: String = "nuke_launch" if nuclear else "plasma_muzzle" if plasma else "pd_muzzle"
	if j50 and nuclear:   # J-50: the missile's launch is a streak flash thrown forward round its tail (never back at the cockpit), a light and eroded smoke along its first metres (no crossed planes, no flash card, no round puffs)
		var ll := J50Fx.num("missile","launch_life_s",0.22)
		var lp: Vector3 = pose.origin+pose.basis.z.normalized()*J50Fx.num("missile","tail_m",4.6)
		unflat_flashes.append({"p":lp,"d":-pose.basis.z.normalized(),"size":J50Fx.num("missile","launch_flash_m",6.0),"c":J50Fx.col("missile","flame_color","ffb347"),"pal":0.0,"left":ll,"life":ll,"roll":float(counters.muzzles)*2.4,"follow":null,"petals":6})
		flash_light(pose.origin,Color("ffb866"),100,3.0,life)
		j50_launches.append({"p":lp,"d":-pose.basis.z.normalized(),"t":0.0,"seed":counters.muzzles})
		if j50_launches.size()>4:j50_launches.pop_front()
		return
	if (unflat or (j50_fence and kind=="unsc_gun")) and not nuclear and not rifle:   # J-20261128-41 (J-50 FENCE: fenced, only a UNSC craft gun): a streak flash along the bore (a soft star from behind), the light, and the smoke below
		unflat_flashes.append({"p":pose.origin,"d":-pose.basis.z.normalized(),"size":2.6 if plasma else J50Fx.num("unsc_tracer","muzzle_size_m",2.6) if (j50 and kind=="unsc_gun") else 1.8,"c":Color("7fb4ff") if plasma else Color("ffb347"),"pal":1.0 if plasma else 0.0,"left":life,"life":life,"roll":float(counters.muzzles)*2.4,"follow":follow})
		flash_light(pose.origin,Color("9acbff") if plasma else Color("ffb866"),35,3.0,life)
		for i in range(5):
			var dir5: Vector3 = -pose.basis.z*float(i+1)*0.3
			stamp("smoke",pose.origin+dir5,2.5,1.1,Color(0.55,0.59,0.62,0.22),pose.basis.y+dir5,2.3,float(i))
		return
	var node := MeshInstance3D.new()
	node.mesh=crossed_plume(id)
	node.material_override=plume_material(id).duplicate()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	node.global_transform=pose
	node.scale=Vector3(size*0.5,size*0.5,size)
	beams.append({"node":node,"left":life,"life":life,"follow":follow,"scale":node.scale})
	if beams.size()>32:beams.pop_front().node.queue_free()
	var gun_v60 := rifle and HitFxV60.on()   # V60 FIX3 (hitfx_v60, P59-7 / hunt C1): a gun's muzzle draws no camera-facing flash card and no grey smoke cards: the 3D crossed flash above, Astra's 3D muzzle carrier (the player's guns) and the light stay
	if not gun_v60:
		stamp("nuke_flash",pose.origin,size*0.4,life,Color(1,1,1,0.35))
	flash_light(pose.origin,Color("9acbff") if plasma else Color("ffb866"),3 if rifle else 100 if nuclear else 35,1.0 if rifle else 3.0,life)
	for i in range(0 if gun_v60 else 2 if rifle else 5):
		var direction: Vector3 = -pose.basis.z*float(i+1)*0.3
		stamp("smoke",pose.origin+direction,0.15 if rifle else 2.5,0.5 if rifle else 1.1,Color(0.55,0.59,0.62,0.22),pose.basis.y*(0.12 if rifle else 1.0)+direction,2.3,float(i))

func impact(p: Vector3,normal: Vector3,plasma: bool,small := false,fx_scale := 1.0) -> void:   # V64 WFX (craftfx_v64): fx_scale shrinks a big impact (the Banshee's and Seraph's main guns)
	counters.impacts += 1
	var _k: float = 1.0 if small else fx_scale   # V64 WFX
	var size := 0.32 if small else (23.0 if plasma else 12.0)*_k
	var tint := Color("a2cfff") if plasma else Color("ffd19a")
	if small and HitFxV60.on() and HitFxV60.bullet(self,p,normal,plasma):
		flash_light(p+normal*0.4,tint,3,1.2,0.18)   # V60 SHOTS: the small light stays (a light, not a picture); no impact card, spark cards, smoke cards or smoke scorch
		return
	var _craft_hit := j50_craft_hit   # J-50 FENCE
	j50_craft_hit = false
	if j50 and not small and (not j50_fence or _craft_hit):   # J-50: a big round's contact is spark streaks and a short streak flash (no camera-facing flash card or spark cards); the light, the 3D puffs and the projected scorch stay
		var hl := J50Fx.num("impact","life_s",0.42)
		j50_hits.append({"p":p+normal*0.15,"n":normal,"size":J50Fx.num("impact","plasma_size_m" if plasma else "unsc_size_m",7.0)*_k,"c":J50Fx.col("impact","plasma_color" if plasma else "unsc_color","ffb347"),"pal":1.0 if plasma else 0.0,"left":hl,"life":hl,"seed":serial+counters.impacts})
		if j50_hits.size()>48:j50_hits.pop_front()
		var _b8j = load("res://fps/v58/b8rest_v58.gd").get_for(game)   # V58 ASTRA2 (b8_hangar_v58): Astra's hangar contact carrier, as before
		if _b8j != null:_b8j.hangar_contact(p,normal,plasma)
		flash_light(p+normal*0.4,tint,65*_k,2.5,0.18)
		if WfxImpact.on():
			WfxImpact.impact(self,p,normal,plasma,_k)
		else:
			for i in range(5):
				stamp("smoke",p+normal*2*_k,9.0*_k,3.0,Color(0.48,0.48,0.52,0.4),normal*3.0*_k,2.5,float(i)*0.2)
		return
	var _w3d := not small and WfxImpact.on()   # V64 WFX (impact3d_v64): a big impact is a 3D burst and a projected decal; the old card stays as a dim, soft core
	var _b8h = load("res://fps/v58/b8rest_v58.gd").get_for(game) if not small else null   # V58 ASTRA2 (b8_hangar_v58): Astra's hangar contact carrier replaces the core stamp (sparks, smoke, light, scorch stay)
	if _b8h == null or not _b8h.hangar_contact(p,normal,plasma):
		stamp("plasma_muzzle" if plasma else "impact",p+normal*0.12,size*(WfxImpact.card_scale() if _w3d else 1.0),WfxImpact.flash_life() if _w3d else 0.28,Color(tint,tint.a*WfxImpact.flash_alpha()) if _w3d else tint,Vector3.ZERO,WfxImpact.flash_growth() if _w3d else 1.8)   # V64 WFX: smaller under impact3d_v64; WFX2: a short, dim, small core (the 3D core puff carries the glow)
	flash_light(p+normal*0.4,tint,3 if small else 65*_k,1.2 if small else 2.5,0.18)
	for i in range(5 if small else (WfxImpact.spark_count() if _w3d else 18)):   # V64 WFX2: fewer, shorter sparks under impact3d_v64
		var angle := float(serial+i)*2.399963
		var dir := (normal+Vector3(sin(angle),cos(angle*1.7),sin(angle*0.7))*0.8).normalized()
		stamp("pd_muzzle",p+normal*0.15,0.06 if small else (WfxImpact.spark_size() if _w3d else 0.9)*_k,(0.3+fmod(float(i)*0.073,0.6)) if not _w3d else WfxImpact.spark_life(i),tint,dir*(3 if small else (WfxImpact.spark_speed() if _w3d else 35.0)*_k),0.2,angle)
	for i in range(2 if small else 0 if _w3d else 5):   # V64 WFX: under impact3d_v64 the 3D smoke puffs replace the five 9 m camera-facing smoke cards
		stamp("smoke",p+normal*(0.3 if small else 2*_k),0.4 if small else 9.0*_k,1.8 if small else 3.0,Color(0.48,0.48,0.52,0.4),normal*(0.2 if small else 3.0*_k),2.5,float(i)*0.2)
	if _w3d:   # V64 WFX: the puffs and the projected scorch / molten pool replace the flat Sprite3D scorch
		WfxImpact.impact(self,p,normal,plasma,_k)
		return
	# A small surface-registered scorch, never painted over a screen/HUD.
	var sprite := Sprite3D.new()
	sprite.texture = textures.nuke_afterglow if plasma else textures.smoke
	sprite.pixel_size = (0.5 if small else 12.0*_k)/512.0
	sprite.modulate = Color(0.25,0.22,0.22,0.55)
	add_child(sprite)
	sprite.global_position = p+normal*0.045
	var up := Vector3.FORWARD if absf(normal.dot(Vector3.UP))>0.95 else Vector3.UP
	sprite.global_basis = Basis.looking_at(normal,up)
	marks.append({"node":sprite,"left":6.0})
	if marks.size()>MAX_MARKS:marks.pop_front().node.queue_free()

func nuclear(p: Vector3,radius: float) -> void:
	counters.nukes+=1
	var flash_alpha := 0.32 if game.motion_setting==0 else 0.65
	stamp("nuke_flash",p,radius*1.4,0.22,Color(1,1,1,flash_alpha),Vector3.ZERO,1.6)
	stamp("nuke_fireball",p,radius*0.95,2.2,Color(1,1,1,0.95),Vector3.ZERO,1.7,0.06)
	stamp("nuke_shockwave",p,radius*0.2,1.5,Color(1,1,1,0.85),Vector3.ZERO,10.0,0.12)
	stamp("nuke_afterglow",p,radius*1.1,6.0,Color(1,0.8,0.65,0.7),Vector3.ZERO,1.4,-0.05)
	flash_light(p,Color("ffbd71"),radius*2,5,0.8)
	for i in range(28 if quality==1 else 14):
		var a := float(i)*2.399963
		var dir := Vector3(sin(a)*cos(a*0.61),cos(a),sin(a*0.61)).normalized()
		stamp("nuke_fireball",p+dir*radius*0.08,radius*0.16,1.1+fmod(float(i)*0.173,1.5),Color(1,0.7,0.4,0.65),dir*radius*0.10,2.3,a*0.06)
		stamp("smoke",p+dir*radius*0.12,radius*0.20,5.0+fmod(float(i)*0.137,2.0),Color(0.37,0.33,0.31,0.30),dir*radius*0.07,2.5,a*0.03)

func sample_path(key: int,p: Vector3,spacing: float,kind: String,width: float,life: float,tint: Color,threshold := 250.0) -> void:
	if fault_no_trails:return
	if not history.has(key):history[key]={"p":p,"carry":0.0};return
	var prev: Dictionary = history[key]
	var distance: float = prev.p.distance_to(p)
	if distance>threshold or not p.is_finite():
		prev.p=p;prev.carry=0.0;counters.teleportBreaks+=1;return
	var at: float = spacing-float(prev.carry)
	var emitted := 0
	while at<=distance and distance>0.0001 and emitted<24:
		var f: float = at/distance
		stamp(kind,prev.p.lerp(p,f),width,life,tint,Vector3.ZERO,1.9,0.14)
		particles.back().left=maxf(0.001,life-(1-f)*1.0/60)
		if kind!="smoke":particles.back().direction=(p-prev.p).normalized()
		counters.trailSamples+=1
		emitted+=1;at+=spacing
	prev.carry=fmod(float(prev.carry)+distance,spacing)
	prev.p=p

func tick(dt: float) -> void:
	if shutting_down:return
	time+=dt
	if HitFxV60.binder!=null:HitFxV60.tick(dt)   # V60 SHOTS
	if WfxImpact.on():WfxImpact.tick(self,dt)   # V64 WFX
	for i in range(recoils.size()-1,-1,-1):
		var recoil: Dictionary = recoils[i]
		recoil.left-=dt
		if not is_instance_valid(recoil.node):recoils.remove_at(i);continue
		recoil.node.position=recoil.base+Vector3.BACK*0.35*pow(clampf(recoil.left/0.16,0,1),2)
		if recoil.left<=0:recoil.node.position=recoil.base;recoils.remove_at(i)
	for i in range(beams.size()-1,-1,-1):
		var beam: Dictionary = beams[i]
		beam.left-=dt
		if beam.left<=0:beam.node.queue_free();beams.remove_at(i);continue
		if is_instance_valid(beam.follow):
			beam.node.global_transform=beam.follow.global_transform
			beam.node.scale=beam.scale
		beam.node.material_override.set_shader_parameter("gain",2.0*beam.left/beam.life)
	for i in range(particles.size()-1,-1,-1):
		var item: Dictionary = particles[i]
		item.left-=dt
		if item.left<=0:particles.remove_at(i);continue
		item.p+=item.velocity*dt
	for i in range(marks.size()-1,-1,-1):
		marks[i].left-=dt
		marks[i].node.modulate.a=minf(0.55,marks[i].left*0.3)
		if marks[i].left<=0:marks[i].node.queue_free();marks.remove_at(i)
	for light in lights:
		light.left=maxf(0,light.left-dt)
		light.node.light_energy=light.energy*light.left/maxf(0.001,light.life)
	var live := {}
	for index in range(engines.size()):
		var e: Dictionary = engines[index]
		var craft: Node3D = e.craft
		if not is_instance_valid(craft):e.holder.visible=false;continue
		if load("res://fps/v66/ffx02/bind.gd").owns(craft):
			e.holder.visible=false;history.erase(100000+index)
			if e.has("trail") and load("res://fps/v68/engfx/engfx.gd").on():(e.trail as Node3D).visible=false   # ENGFX V68: the Astra ribbon (laid from the rest-pose sockets: the off-axis yellow streak) steps aside too
			continue   # FFX02: this craft draws the approved FFX-02 plumes
		if load("res://fps/v66/vehsweep/torch.gd").owns(craft):e.holder.visible=false;history.erase(100000+index);continue   # V66 VEHSWEEP (vehsweep_torch_v66): the Hawk's torch replaces the generic plume; the Falcon (tilt-rotor) has none
		if craft.has_meta("vulengines_v66"):e.holder.visible=false;history.erase(100000+index);continue   # VULGHOST (vulengines_v66): this craft draws its own engines
		if not craft.visible:e.holder.visible=false;continue   # V66 CRASH: a craft hidden while its wreck lies (V65 never hides a craft)
		if not e.holder.visible and not shutting_down:e.holder.visible=true   # V66 CRASH: back on its pad (only V66 CRASH hides a holder outside shutdown)
		var active: bool = not craft.landed and not craft.inspection_frozen
		if active and craft.has_meta("cr66") and String((craft.get_meta("cr66") as Dictionary).get("state","ok"))!="ok":active=false   # V66 CRASH: a disabled craft's engines are out
		var demand: float = clampf(craft.velocity.length()/float(craft.tuning.maximum),0,1) if active else 0.0
		var target: float = 1.6 if craft.boost_active else 0.2+demand*0.8 if active else 0.035
		if active and craft.actor_id=="pelican" and not craft.plane_mode():target=0.65 if not craft.boost_active else 1.15
		e.burn=lerpf(e.burn,target,1-exp(-9*dt))
		var p: Vector3 = (e.sock as Node3D).global_position if e.has("sock") and is_instance_valid(e.sock) else craft.to_global(e.socket)   # V68 ENGGLOW: the trail starts at the drawn nozzle
		var key: int = 100000+index
		live[key]=true
		if e.has("trail"):
			var moving: bool = active and craft.velocity.length()>8
			(e.trail as Node3D).advance(p,time,moving,1.0,1.0,craft.global_basis.z)
			if not moving:history.erase(key)
		elif active and craft.velocity.length()>8:
			var cov: bool = craft.actor_id=="seraph"
			sample_path(key,p,3.0 if quality==1 else 6.0,"cov_engine" if cov else "smoke",0.7 if cov else 2.0,0.22 if cov else 0.72,Color(0.65,0.8,1,0.36) if cov else Color(0.55,0.59,0.62,0.22))
		else:history.erase(key)
	var rover: Node3D = game.rover
	if absf(rover.drift_angle)>10 and rover.linear_velocity.length()>8 and rover.contact_count>0:
		var wheel_index := 0
		for child in rover.get_children():
			if child is VehicleWheel3D:
				var key: int = 200000+wheel_index
				live[key]=true
				var p: Vector3 = child.global_position-Vector3.UP*0.32
				sample_path(key,p,0.7 if quality==1 else 1.4,"smoke",0.85,1.1,Color(0.9,0.92,0.95,0.55))
				wheel_index+=1
	for projectile in game.combat.projectiles:
		var key: int = projectile.node.get_instance_id()
		live[key]=true
		if projectile.nuclear and j50:
			pass   # J-50: exhaust streak and eroded smoke trail in render_frame (no smoke cards, no flash / glow cards)
		elif projectile.nuclear:
			var aft: Vector3 = -projectile.velocity.normalized()
			sample_path(key,projectile.position+aft*7.5,12.0 if quality==1 else 24.0,"smoke",10.0,1.8,Color(0.8,0.83,0.87,0.34),250.0)
			stamp("nuke_flash",projectile.position+aft*6.5,3.0,0.045,Color(1,0.7,0.35,0.85))
			stamp("far_glow",projectile.position,18.0,0.045,Color(1,0.9,0.7,0.4))
		elif unflat or (j50_fence and bool(projectile.get("unsc_j50",false))):   # J-50 FENCE: fenced, only a UNSC craft round leaves the sprite trail
			pass   # J-20261128-41: drawn as one streak in render_frame
		elif not projectile.get("bolt3d", false):   # V58 ARMS: a 3D bolt (the Seraph's pods) is its own model, not the flat sprite trail
			var pd: bool = projectile.color.b<0.8
			sample_path(key,projectile.position,4.0 if pd else 6.0,"pd_muzzle" if pd else "cov_engine",8.0 if pd else 18.0,0.035 if pd else clampf(140.0/projectile.velocity.length(),0.025,0.12),Color("ffe2ad") if pd else Color("9ccfff"),300.0)
			stamp("nuke_flash" if pd else "plasma_muzzle",projectile.position,0.8 if pd else 5.0,0.035,Color(1,0.8,0.5,0.8) if pd else Color(0.6,0.8,1,0.85))
			particles.back().direction=projectile.velocity.normalized()
	for key in history.keys():
		if not live.has(key):history.erase(key)
	# Real structural damage leaves a low-rate smoke leak at the actual hit.
	if game.combat.last_hit.has("position") and fmod(time,0.18)<dt:
		var id: String = game.combat.last_hit.capital
		var health: float = game.combat.capitals[id].health/game.combat.capitals[id].maximum
		if health<0.95 and game.combat.last_hit.weapon!="":
			stamp("smoke",game.combat.last_hit.position,13,2.5,Color(0.4,0.42,0.45,0.4),Vector3(0,1,0),2.6,0.1)
	counters.peakLights=maxi(counters.peakLights,active_lights())

func active_lights() -> int:
	var count := 0
	for light in lights:
		if light.left>0:count+=1
	return count

var _warm_left := 4   # V57_2 HANGAR B3: frames left of the batch warm-up
func render_frame() -> void:
	var camera: Camera3D = game.get_viewport().get_camera_3d()
	if camera==null:return
	var counts := {}
	for id in batches:counts[id]=0
	for item in particles:
		var id: String = item.id
		if not batches.has(id):continue
		var index: int = counts[id]
		if index>=BATCH_CAP:continue
		var u: float = clampf(1-float(item.left)/float(item.life),0,1)
		var p: Vector3 = item.p
		if is_instance_valid(item.follow):p=item.follow.global_position
		var size: float = item.size*lerpf(1,float(item.growth),u)
		var angle: float = float(item.phase)+float(item.spin)*u
		if item.direction.length_squared()>0.1:
			var projected := Vector2(camera.global_basis.x.dot(item.direction),camera.global_basis.y.dot(item.direction))
			angle=atan2(projected.y,projected.x)-PI/2 if projected.length_squared()>0.00001 else 0.0
		var basis: Basis = camera.global_basis*Basis(Vector3.BACK,angle)
		basis=basis.scaled(Vector3(size,size,size))
		var tint: Color = item.color
		var fade: float = pow(1-u,1.1)
		if id=="smoke":fade*=smoothstep(0,0.12,u)
		tint.a*=fade
		var mm: MultiMesh = batches[id].multimesh
		mm.set_instance_transform(index,Transform3D(basis,p))
		mm.set_instance_color(index,tint)
		counts[id]=index+1
	if _warm_left>0 and load("res://fps/merge02/hangar_v572.gd").on("fxwarm_v572"):
		# V57_2 HANGAR B3 (fxwarm_v572): the first time a batch draws, the renderer builds its shader (100-500 ms in the Compatibility renderer): that landed in the middle of the first
		# firefight. For the first few frames every unused batch draws one near-invisible instance two metres in front of the camera, so the build happens as the world appears.
		_warm_left -= 1
		for id in batches:
			if counts[id]==0:
				var wmm: MultiMesh = batches[id].multimesh
				wmm.set_instance_transform(0,Transform3D(camera.global_basis.scaled(Vector3(0.002,0.002,0.002)),camera.global_position-camera.global_basis.z*2.0))
				wmm.set_instance_color(0,Color(1,1,1,0.02))
				counts[id]=1
	for id in batches:batches[id].multimesh.visible_instance_count=counts[id]
	if unflat or j50_fence:   # J-50 FENCE
		_unflat_render()
	for e in engines:
		if not is_instance_valid(e.craft):continue
		var pose: Transform3D = e.craft.get_global_transform_interpolated()
		var on_sock: bool = e.has("sock") and is_instance_valid(e.sock)
		if on_sock:   # V68 ENGGLOW: on the drawn nozzle, turned the way the node turns (its pivot's tilt included: no extra hover turn)
			var sk: Node3D = e.sock
			e.holder.global_transform = Transform3D(sk.global_basis.orthonormalized() * (e.rel as Basis), sk.global_position)
		else:
			e.holder.global_transform = pose*Transform3D(Basis.IDENTITY,e.socket)
		var length_m := 11.0 if e.craft.actor_id=="longsword" else 7.0 if e.craft.actor_id=="pelican" else 12.0
		var width_m := 4.8 if e.craft.actor_id=="longsword" else 2.6 if e.craft.actor_id=="pelican" else 2.2
		e.plume.scale = Vector3(width_m,width_m,length_m)*maxf(0.035,float(e.burn))
		if on_sock:pass
		elif load("res://fps/v66/pelmode/pelmode.gd").owns(e.craft):e.holder.rotate_object_local(Vector3.RIGHT,load("res://fps/v66/pelmode/pelmode.gd").plume_turn(e.craft))   # V66 PELMODE (pelmodefx_v66, #91): the plumes turn with the nacelles (dropmode tilt_b)
		elif e.craft.actor_id=="pelican" and not e.craft.plane_mode():e.holder.rotate_object_local(Vector3.RIGHT,PI/2)
	for id in materials:
		materials[id].set_shader_parameter("clock",time)
		materials[id].set_shader_parameter("gain",1.15)

## J-20261128-41: every live aircraft bolt as one streak (a hot slug with a speed-scaled tail, never behind the muzzle), and the streak muzzle flashes
func _unflat_render() -> void:
	streaks.clear()
	if rounds != null:
		rounds.clear()
	var dt := get_process_delta_time()
	for i in range(unflat_flashes.size()-1,-1,-1):
		var f: Dictionary = unflat_flashes[i]
		f.left -= dt
		if f.left<=0:unflat_flashes.remove_at(i);continue
		var at: Vector3 = f.p
		if is_instance_valid(f.follow):at=(f.follow as Node3D).global_position
		streaks.flash(at,f.d,float(f.size),f.c,1.0-float(f.left)/float(f.life),float(f.roll),int(f.get("petals",4)),float(f.pal))
	if game.combat!=null:
		for projectile in game.combat.projectiles:
			if projectile.nuclear and j50:_j50_missile(projectile)
			if projectile.nuclear or projectile.get("bolt3d",false):continue
			if j50_fence and not bool(projectile.get("unsc_j50",false)):continue   # J-50 FENCE: every other bolt keeps the look it had
			if not (projectile.get("vfx2",[]) as Array).is_empty():continue   # the WFX-01 package draws this bolt (no double)
			var v: Vector3 = projectile.velocity
			var spd := v.length()
			if spd<1.0:continue
			var head: Vector3 = projectile.position
			var tail_len := minf(clampf(spd*0.024,4.0,30.0),float(projectile.travelled)+0.5)
			var pd: bool = projectile.color.b<0.8
			if j50 and bool(projectile.get("unsc_j50",false)):   # J-50: a UNSC craft's round is an orange tracer: an opaque white-hot needle, an orange halo and a long burning trace (never a card, never blue). The ship's PD turret keeps J-41's thin streak.
				_j50_tracer(head,v/spd,spd,float(projectile.travelled))
				continue
			if rounds != null and not pd:   # J-60: a blue plasma comet (teardrop head) and a thin fading wake
				var dn := v / spd
				if load("res://wfx01/streak/fable_bolt.gd").on():   # J-20261128-80: the new bolt (the heavy fighter's look) for a craft gun without a package
					load("res://wfx01/streak/fable_bolt.gd").of(self).bolt("heavy", head, dn, spd, float(projectile.travelled), int(projectile.node.get_instance_id() % 97))
				elif Streak.vibe():   # round 5: the same saturated bolt as the Amalgam packages
					var hh := Color("3f6dff").h
					rounds.comet(head, dn, 0.35, 7.7, Color(Color.from_hsv(hh, 1.0, 0.8), 0.55))
					streaks.add(head - dn * 7.7, head - dn * 0.4, Color.from_hsv(hh, 1.0, 0.85), 0.6, 0.15, 2, 2.0, 0.85)
					streaks.add(head - dn * minf(tail_len, 12.0), head - dn * 3.5, Color.from_hsv(hh, 1.0, 0.8), 0.21, 0.3, false, 2.0, 0.9)
				else:
					var bc := Color(Color("3f6dff").darkened(0.35), 0.12) if Streak.blue_tone() else Color("5f8dff")
					var bp := 2.0 if Streak.blue_tone() else 1.0   # round 4: blue toned down
					rounds.comet(head, dn, 0.3, 4.8, bc)
					streaks.add(head - dn * 5.2, head - dn * 0.9, Color(bc, 1.0), 0.42 if bp > 1.5 else 0.72, 0.15, 2, bp, (0.5 if bp > 1.5 else 0.55) if Streak.r3() else 0.9)
					streaks.add(head - dn * (minf(tail_len, 12.0) if bp > 1.5 else tail_len), head - dn * 1.8, Color(bc, 1.0), 0.1 if bp > 1.5 else 0.14, 0.3, false, bp, (0.85 if bp > 1.5 else 0.45) if Streak.r3() else 0.6)
			else:
				streaks.add(head-v/spd*tail_len,head,Color("ffcf8a") if pd else Color("8cc4ff"),0.12 if pd else 0.3,0.3,true,0.0 if pd else 1.0)
	if j50:
		_j50_render(dt)
	streaks.commit()
	if rounds != null:
		rounds.commit()

## J-50: one UNSC tracer round (head = where the round is, dn = its unit direction)
func _j50_tracer(head: Vector3,dn: Vector3,spd: float,travelled: float) -> void:
	if J50Fx.tracer_r2_on():J50Fx.tracer_r2(self,head,dn,spd,travelled);return   # J-50 R2 (6 Dec): the sharper tracer and its smoke wisp
	var tl := minf(clampf(spd*J50Fx.num("unsc_tracer","trace_s",0.024),J50Fx.num("unsc_tracer","trace_min_m",8.0),J50Fx.num("unsc_tracer","trace_max_m",45.0)),travelled+0.5)
	streaks.add(head-dn*tl,head,J50Fx.col("unsc_tracer","trace_color","ff9a2e"),J50Fx.num("unsc_tracer","trace_width_m",0.2),0.3,2,0.0,0.9)
	streaks.add(head-dn*minf(J50Fx.num("unsc_tracer","slug_len_m",5.0),tl),head+dn*0.3,J50Fx.col("unsc_tracer","slug_color","ffe2a0"),J50Fx.num("unsc_tracer","slug_width_m",0.34),J50Fx.num("unsc_tracer","slug_core",0.15),3,0.0,1.0)
	var bl := minf(J50Fx.num("unsc_tracer","body_len_m",14.0),tl)
	if bl>0.5:   # the round: an opaque white-hot needle with a saturated orange rim (a 3D body, never a card; opaque so it reads on bright sand)
		rounds.comet(head,dn,J50Fx.num("unsc_tracer","body_radius_m",0.3),bl,Color(J50Fx.col("unsc_tracer","body_color","ff9a1e"),J50Fx.num("unsc_tracer","body_hot",1.0)))

## J-50: the Longsword's missile in flight: an exhaust flame (two streaks: the plume and its hot core, flickering) and a noise-eroded smoke trail laid along its path
## (stateless: the round flies straight, so every point's age is how long ago it passed). The body is the game's own 3D mesh.
func _j50_missile(projectile: Dictionary) -> void:
	var v: Vector3 = projectile.velocity
	var spd := v.length()
	if spd<1.0:return
	var dn := v/spd
	var pos: Vector3 = projectile.position
	var tail := pos-dn*J50Fx.num("missile","tail_m",4.6)
	var fl := 0.88+0.12*sin(time*47.0+float(int(projectile.node.get_instance_id())%97))
	var fc := J50Fx.col("missile","flame_color","ffb347")
	var flown := float(projectile.travelled)
	var flen := minf(J50Fx.num("missile","flame_len_m",17.0)*fl,flown+1.0)
	streaks.add(tail-dn*flen,tail+dn*0.4,fc,J50Fx.num("missile","flame_width_m",1.25),0.3,2,0.0,0.95)
	streaks.add(tail-dn*minf(J50Fx.num("missile","core_len_m",7.0)*fl,flen),tail+dn*0.5,Color(1.0,0.95,0.8),J50Fx.num("missile","core_width_m",0.6),0.5,false,0.0,1.0)
	var life := J50Fx.num("missile","trail_life_s",2.0)
	var step := J50Fx.num("missile","trail_step_m",16.0)
	var w0 := J50Fx.num("missile","trail_w0_m",0.9)
	var w1 := J50Fx.num("missile","trail_w1_m",5.5)
	var dens := J50Fx.num("missile","trail_dens",0.85)
	var side := dn.cross(Vector3.UP).normalized() if absf(dn.y)<0.98 else Vector3.RIGHT
	var s := maxf(flown-flen*0.6,0.0)   # the trail starts inside the flame's tail and runs back toward the launch point
	var origin := tail-dn*flown
	var n := 0
	var nmax := int(J50Fx.num("missile","trail_max_seg",180.0))
	while s>0.0 and n<nmax:
		var s0 := maxf(s-step,0.0)
		var age := ((flown-s)/spd)/life
		if age>=1.0:break
		var age0 := minf(((flown-s0)/spd)/life,1.0)
		var a := origin+dn*maxf(s0-step*0.5,0.0)+Vector3.UP*2.2*age0*age0+side*sin(s0*0.045+1.3)*2.4*age0
		var b := origin+dn*(s+step*0.5)+Vector3.UP*2.2*age*age+side*sin(s*0.045+1.3)*2.4*age
		rounds.smoke(a,b,lerpf(w0,w1,sqrt(clampf(age,0.0,1.0))),age,dens*clampf((flown-s)/20.0,0.2,1.0),-J50Fx.num("missile","trail_dark",0.35))
		s = s0
		n += 1

## J-50: contacts, launches and box bolts drawn into the shared streak / smoke batches this frame
func _j50_render(dt: float) -> void:
	if J50Fx.tracer_r2_on():J50Fx.wisps_tick(self,dt)   # J-50 R2: the tracer smoke wisps
	for i in range(j50_hits.size()-1,-1,-1):
		var h: Dictionary = j50_hits[i]
		h.left -= dt
		if h.left<=0:j50_hits.remove_at(i);continue
		var u := 1.0-float(h.left)/float(h.life)
		streaks.sparks(h.p,h.n,float(h.size),h.c,u,int(J50Fx.num("impact","sparks",11.0)),int(h.seed),float(h.pal))
		streaks.flash(h.p,h.n,float(h.size)*0.3,h.c,minf(u*2.5,1.0),float(h.seed)*1.7,5,float(h.pal))
	for i in range(j50_launches.size()-1,-1,-1):
		var l: Dictionary = j50_launches[i]
		l.t += dt
		var la := float(l.t)/2.4
		if la>=1.0:j50_launches.remove_at(i);continue
		var ld: Vector3 = l.d
		var lp: Vector3 = l.p
		var lside := ld.cross(Vector3.UP).normalized() if absf(ld.y)<0.98 else Vector3.RIGHT
		var lup := lside.cross(ld).normalized()
		var reach := J50Fx.num("missile","launch_smoke_reach_m",26.0)*(1.0-exp(-float(l.t)*2.6))
		for k in range(9):   # stubby billows set across the blast (never a carpet along it): each reads as an eroded mass from behind and from the side
			var ang := TAU*float(k)/9.0+float(l.seed)*0.7
			var rad := lside*cos(ang)+lup*sin(ang)
			var f := 0.25+0.75*fmod(float(k)*0.618,1.0)
			var c := lp+ld*reach*f+rad*reach*0.22*f+Vector3.UP*3.0*la*la
			var wseg := J50Fx.num("missile","launch_smoke_w_m",5.0)*(0.3+0.7*sqrt(la))*(0.7+0.5*f)
			rounds.smoke(c-rad*wseg*0.9,c+rad*wseg*0.9,wseg,la,0.75)
	for i in range(j50_tracers.size()-1,-1,-1):
		var t: Dictionary = j50_tracers[i]
		t.left -= dt
		if t.left<=0:j50_tracers.remove_at(i);continue
		var tu := 1.0-float(t.left)/float(t.life)
		var ta: Vector3 = t.a
		var tb: Vector3 = t.b
		var share := J50Fx.num("boxbolt","tail_share",0.45)
		var hf := clampf(tu*(1.0+share),0.0,1.0)   # the head runs the line; the tail follows and closes on the far end
		var tf := clampf(tu*(1.0+share)-share,0.0,1.0)
		streaks.add(ta.lerp(tb,tf),ta.lerp(tb,hf),t.c,float(t.w),0.4,2,float(t.pal),1.0)

## J-50: a hitscan shot's line as one streak (the J-35 tracer() idea in the game's shared batch): a -> b in `life` seconds. width = glow half-width, metres.
## Returns false when J-50 is off (the caller draws its old box).
func tracer_j50(a: Vector3,b: Vector3,color: Color,life: float,width: float) -> bool:
	if not j50 or j50_fence or not a.is_finite() or not b.is_finite() or life<=0.0:return false
	var warm := color.r>=color.b   # warm = a UNSC round (palette 0: orange glow, yellow-hot core); cool = plasma (palette 1, the given colour)
	j50_tracers.append({"a":a,"b":b,"c":color,"left":life,"life":life,"w":maxf(width*J50Fx.num("boxbolt","width_scale",1.0),J50Fx.num("boxbolt","min_width_m",0.03)),"pal":0.0 if warm else 1.0})
	if j50_tracers.size()>96:j50_tracers.pop_front()
	return true

func clear() -> void:
	unflat_flashes.clear()
	j50_hits.clear();j50_tracers.clear();j50_launches.clear()
	if streaks!=null:   # J-50 FENCE: the fenced batches too
		streaks.clear();streaks.commit()
	particles.clear();history.clear()
	if HitFxV60.binder!=null:HitFxV60.clear()   # V60 SHOTS
	if WfxImpact.on():WfxImpact.clear(self)   # V64 WFX
	for recoil in recoils:
		if is_instance_valid(recoil.node):recoil.node.position=recoil.base
	recoils.clear()
	for beam in beams:beam.node.queue_free()
	beams.clear()
	for mark in marks:mark.node.queue_free()
	marks.clear()
	for light in lights:light.left=0.0;light.node.light_energy=0
	for id in batches:batches[id].multimesh.visible_instance_count=0

func shutdown() -> void:
	clear();shutting_down=true
	for e in engines:e.holder.visible=false

func projectile_model(model: Node3D,nuclear_round: bool) -> void:
	if not nuclear_round:return
	if j50:return   # J-50: the exhaust is a streak flame in render_frame (no crossed planes)
	var plume := MeshInstance3D.new()
	plume.mesh = crossed_plume("nuke_exhaust")
	plume.material_override = plume_material("nuke_exhaust")
	plume.position = Vector3(0,0,4)
	plume.scale = Vector3(2,2,9)
	plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.add_child(plume)

func recoil_turret(pitch: Node3D) -> void:
	# Only the rendered barrel mesh moves; the bore marker and game aim do not.
	for child in pitch.get_children():
		if not child is MeshInstance3D:continue
		var found := false
		for recoil in recoils:
			if recoil.node==child:recoil.left=0.16;found=true
		if not found:recoils.append({"node":child,"base":child.position,"left":0.16})
