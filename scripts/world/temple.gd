class_name Temple
extends Node3D

var env := Environment.new()
var sun := DirectionalLight3D.new()
var kit: Palette
var pool: Array[Sector] = []
var tiger: Tiger
var camera := Chase.new()
var areas: Array[GPUParticles3D] = []
var footlight := OmniLight3D.new()
var time := 0.
var last_zone := -1
var last_i := -999
var key := 0
var ready_count := 0
const POOL := 8

func setup() -> void:
	kit = Palette.new()
	var sky := Sky.new()
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = preload("res://assets/shaders/night.gdshader")
	sky_mat.set_shader_parameter("galaxy",preload("res://assets/nebula.jpg"))
	sky.sky_material = sky_mat
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("7b9ad9")
	env.ambient_light_energy = .73
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = .88
	env.tonemap_white = 4.
	env.glow_intensity = .65
	env.glow_bloom = .018
	env.glow_hdr_threshold = 1.45
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.fog_enabled = true
	env.fog_sky_affect = .065
	env.fog_density = .011
	env.fog_light_color = Color("456ca1")
	env.volumetric_fog_density = .005
	env.volumetric_fog_albedo = Color("7093d0")
	env.volumetric_fog_length = 61
	env.volumetric_fog_sky_affect = .05
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 1.15
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	add_child(sun)
	sun.rotation_degrees = Vector3(-44,-37,-14)
	sun.light_color = Color("b7d6ff")
	sun.light_energy = 1.13
	add_child(camera)
	camera.near = .12
	camera.far = 192
	camera.current = true
	tiger = preload("res://scenes/Tiger.tscn").instantiate()
	add_child(tiger)
	tiger.create(kit)
	add_child(footlight)
	footlight.light_energy = 2.1
	footlight.light_color = Color("2acbff")
	footlight.omni_range = 3.66
	for k in ["fire","leaf","orb"]:
		var fx := GPUParticles3D.new()
		var mat := ParticleProcessMaterial.new()
		mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		mat.emission_box_extents = Vector3(11,6,21)
		mat.direction = Vector3(.5,-.3,1.)
		mat.spread = 44
		mat.gravity = Vector3(0,-.43 if k=="leaf" else .12,0)
		mat.initial_velocity_min = .3
		mat.initial_velocity_max = 1.45
		mat.scale_min = .026
		mat.scale_max = .27 if k=="leaf" else .089
		mat.angular_velocity_min = -80
		mat.angular_velocity_max = 80
		fx.process_material = mat
		fx.draw_pass_1 = kit.models[k]
		fx.material_override = kit.mats[k]
		fx.lifetime = 4.6
		fx.preprocess = 2.
		fx.visibility_aabb = AABB(Vector3(-18,-10,-28),Vector3(36,26,65))
		add_child(fx)
		areas.append(fx)
	apply()

func apply() -> void:
	Options.apply(get_viewport(),env,sun)
	tiger.skin()
	for i in areas.size():
		var quality: int = Profile.settings.particles
		areas[i].amount = [1,65,138,260][quality] if i!=1 else [1,12,27,49][quality]
		areas[i].emitting = quality>0

func next_sector(seed_value: int) -> void:
	var sector := Sector.new()
	add_child(sector)
	sector.init(kit)
	pool.append(sector)
	sector.build(ready_count-1,seed_value)
	sector.position.z = -sector.start
	ready_count += 1
	key = seed_value

func reset(r: Runner,new_key: int) -> void:
	if key!=new_key:
		for s in pool:
			s.index = -999
	else:
		for s in pool:
			s.checked = false
			for g in s.gems:
				g.visible = s.index>=0
	last_i = -999
	last_zone = -1
	key = new_key
	adjust(r)

func adjust(r: Runner) -> void:
	var i := floori(r.distance/Route.LENGTH)
	if i==last_i:
		return
	last_i = i
	for sector in pool:
		var wanted := i-1+posmod(pool.find(sector)-i,POOL)
		if sector.index!=wanted:
			sector.build(wanted,key)

func update(r: Runner,mode: String,dt: float,snap: bool=false) -> void:
	time += dt*(.52 if r.times[3]>0 else 1.)
	adjust(r)
	var z := Route.biome(last_i)
	var f := 1. if last_zone<0 or snap else 1.-exp(-dt*1.6)
	last_zone = z
	env.fog_light_color = env.fog_light_color.lerp(Color(["334f87","8b5a71","737ecc","173666"][z]),f)
	env.fog_density = lerpf(env.fog_density,[.0105,.012,.008,.023][z],f)
	sun.light_color = sun.light_color.lerp(Color(["b7d6ff","ffd095","e1ceff","70adff"][z]),f)
	for sector in pool:
		sector.update(r,time,mode=="play")
	var d := r.distance
	tiger.position = Route.point(d,r.lateral,r.height,d)
	tiger.rotation.y = Route.yaw(d)
	tiger.update(r,mode,dt)
	footlight.position = tiger.position+Vector3(0,.45,.43)
	footlight.light_energy = 1.45 if r.times[2]>0 else .57
	footlight.light_color = Color("ff384e") if r.grace>1.01 else Color("2cdcff")
	for i in 5:
		if r.times[i]>0:
			footlight.light_color = Color(["39aaff","ffff55","ff932b","d242ff","48ffad"][i])
			footlight.light_energy = 1.76
	camera.follow(r,mode,dt,snap)
	for fx in areas:
		fx.position = tiger.position+Vector3(0,4,-10)
	Sound.water.position = Route.point(d,14,1,d)
