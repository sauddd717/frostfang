class_name Palette
extends RefCounted

var models: Dictionary = {}
var mats: Dictionary = {}

static func pbr(hex: String, glow: float=0., metal: float=.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.metallic = metal
	m.roughness = .78-.51*metal
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if glow>0:
		m.emission_enabled = true
		m.emission = Color(hex)
		m.emission_energy_multiplier = glow
	return m

static func ball() -> SphereMesh:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 16
	sphere.rings = 9
	sphere.radius = .5
	sphere.height = 1.
	return sphere

func register(key: String,mesh: Mesh,mat: Material) -> void:
	models[key] = mesh
	mats[key] = mat

func _init() -> void:
	var slab := Shapes.stone()
	var gold := pbr("e7a54e",.25,.68)
	var flame := pbr("ffaf31",3.45)
	var aqua := pbr("25dfff",1.54,.32)
	var dark := pbr("203251",.03,.25)
	var rock := Shapes.lathe([Vector2(.06,-.55),Vector2(.42,-.2),Vector2(.53,.09),Vector2(.4,.37),Vector2(.1,.52),Vector2(0,.54)],9,.33)
	var block := Shapes.lathe([Vector2(.57,-.5),Vector2(.57,.5),Vector2(0,.5)],8)
	for key in ["stone","slate","cliff","paver","ice"]:
		var m := pbr({"stone":"91abcd","slate":"56749a","cliff":"30496e","paver":"7791b5","ice":"67b5d3"}[key])
		m.albedo_texture = load("res://assets/basalt.png")
		m.normal_enabled = true
		m.normal_texture = load("res://assets/basalt_normal.png")
		m.normal_scale = .45
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		m.roughness = .22 if key=="ice" else .65
		register(key,rock if key=="cliff" else slab,m)
	register("rock",rock,mats.stone)
	register("drum",block,mats.slate)
	register("cap",block,gold)
	register("brass",slab,gold)
	register("ink",slab,dark)
	register("tile",slab,aqua)
	register("sun",slab,flame)
	register("fire",ball(),flame)
	register("orb",ball(),aqua)
	register("moss",rock,pbr("156660",.08))
	register("pole",Shapes.lathe([Vector2(.6,-.5),Vector2(.4,.5)],10,.14),pbr("483742"))
	register("post",Shapes.lathe([Vector2(.52,-.5),Vector2(.45,.45),Vector2(.5,.5),Vector2(0,.5)],12,.06),mats.stone)
	register("roof",Shapes.lathe([Vector2(.68,-.5),Vector2(.35,-.05),Vector2(.05,.5)],6),gold)
	register("lamp",Shapes.lathe([Vector2(.42,-.5),Vector2(.54,.29),Vector2(.41,.5)],6),flame)
	var shard := Shapes.lathe([Vector2(0,-.5),Vector2(.48,-.06),Vector2(.4,.18),Vector2(0,.5)],6)
	for key in ["shard","opal"]:
		var gem := ShaderMaterial.new()
		gem.shader = preload("res://assets/shaders/crystal.gdshader")
		gem.set_shader_parameter("tint",Vector3(.034,1.17,1.62) if key=="shard" else Vector3(.49,.144,1.35))
		register(key,shard,gem)
	register("ruby",shard,pbr("ff3f54",2.7))
	register("warn",slab,mats.ruby)
	register("bark",block,pbr("7e4436"))
	register("jets",slab,ShaderMaterial.new())
	mats.jets.shader = load("res://assets/shaders/cascade.gdshader")
	for k in ["frond","leaf","bud","bloom"]:
		var leaf := ShaderMaterial.new()
		leaf.shader = load("res://assets/shaders/foil.gdshader")
		var c := Color({"frond":"21937b","leaf":"19b68b","bud":"28f9ee","bloom":"fb578a"}[k])
		leaf.set_shader_parameter("color",Vector3(c.r,c.g,c.b))
		leaf.set_shader_parameter("light",1.35 if k in ["bud","bloom"] else .12)
		register(k,Shapes.frond(k=="frond"),leaf)
	var hoop := TorusMesh.new()
	hoop.inner_radius = .423
	hoop.outer_radius = .5
	hoop.rings = 40
	hoop.ring_segments = 6
	register("ring",hoop,gold)
	register("halo",hoop,aqua)

func one(parent: Node3D,key: String,at: Vector3,size: Vector3,rot:=Vector3.ZERO) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	obj.mesh = models[key]
	obj.material_override = mats[key]
	parent.add_child(obj)
	obj.transform = Transform3D(Basis.from_euler(rot).scaled_local(size),at)
	return obj
