class_name Tiger
extends Node3D

const CLIPS := ["idle","walk","run","sprint","jump","land","slide","left","right","hurt","fall","victory"]
const LENGTHS := [3.2,.86,.48,.38,.7,.16,.77,.44,.44,.31,1.05,1.7]
var rig := Skeleton3D.new()
var anim := AnimationPlayer.new()
var tree := AnimationTree.new()
var state: AnimationNodeStateMachinePlayback
var parts: Dictionary = {}
var pelts: Array[ShaderMaterial] = []
var ball := Palette.ball()
var ink := Palette.pbr("071326",.04)
var white := Palette.pbr("f1f5ff",.21)
var light := Palette.pbr("29edff",2.1)
var gold := Palette.pbr("e6ae53",.4,.56)
var active := ""
var kit: Palette
var aura: MeshInstance3D
var steps: GPUParticles3D
var power_fx: GPUParticles3D
var shadow: MeshInstance3D
var blink: Array[Node3D] = []
var elapsed := 0.

func bone(tag: String,parent: String,at: Vector3) -> void:
	var id := rig.get_bone_count()
	rig.add_bone(tag)
	if parent!="":
		rig.set_bone_parent(id,rig.find_bone(parent))
	rig.set_bone_rest(id,Transform3D(Basis.IDENTITY,at))
	var attachment := BoneAttachment3D.new()
	rig.add_child(attachment)
	attachment.bone_name = tag
	parts[tag] = attachment

func form(tag: String,p: Vector3,size: Vector3,mat: Material,angle:=Vector3.ZERO) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = ball
	part.material_override = mat
	parts[tag].add_child(part)
	part.transform = Transform3D(Basis.from_euler(angle).scaled_local(size),p)
	return part

func skin() -> void:
	var a: int = Profile.settings.skin
	var accent := Color(["2edfff","ff9e36","ef72ff"][a])
	light.albedo_color = accent
	light.emission = accent
	for mat in pelts:
		mat.set_shader_parameter("ivory",Color(["eff5ff","ffc776","b1abea"][a]))
		mat.set_shader_parameter("rune",accent)

func create(assets: Palette) -> void:
	kit = assets
	ball.rings = 17
	ball.radial_segments = 26
	rig.name = "Bones"
	add_child(rig)
	for j in 4:
		var fur := ShaderMaterial.new()
		fur.shader = preload("res://assets/shaders/fur.gdshader")
		fur.set_shader_parameter("region",j)
		pelts.append(fur)
	skin()
	bone("Body","",Vector3(0,1.03,0))
	bone("Neck","Body",Vector3(0,.16,-.65))
	bone("Head","Neck",Vector3(0,.23,-.41))
	# Tapered barrel, chest, nape and shoulders overlap along the spine.
	form("Body",Vector3(0,.012,.05),Vector3(.81,.84,1.98),pelts[0])
	form("Body",Vector3(0,.0,-.42),Vector3(.87,.96,1.21),pelts[0])
	form("Body",Vector3(0,.0,.655),Vector3(.81,.81,.95),pelts[0])
	form("Neck",Vector3(0,.053,-.09),Vector3(.77,.81,.95),pelts[0],Vector3(.43,0,0))
	form("Head",Vector3.ZERO,Vector3(.83,.757,.768),pelts[2])
	form("Head",Vector3(0,-.182,-.246),Vector3(.54,.37,.39),white)
	for s in [-1,1]:
		form("Head",Vector3(s*.296,.297,.062),Vector3(.241,.273,.145),ink,Vector3(.12,0,-s*.46))
		form("Head",Vector3(s*.306,.31,.129),Vector3(.116,.113,.055),white)
		form("Head",Vector3(s*.306,.307,-.006),Vector3(.166,.164,.081),Palette.pbr("bc8688"))
		form("Head",Vector3(s*.302,-.081,-.121),Vector3(.29,.45,.42),pelts[2],Vector3(.04,0,s*.43))
		form("Head",Vector3(s*.169,.013,-.343),Vector3(.205,.123,.104),ink,Vector3(.02,-s*.38,s*.28))
		blink.append(form("Head",Vector3(s*.164,.013,-.382),Vector3(.124,.075,.067),light,Vector3(0,-s*.36,s*.22)))
		form("Head",Vector3(s*.16,.012,-.41),Vector3(.035,.059,.018),ink)
		form("Head",Vector3(s*.196,.105,-.322),Vector3(.185,.05,.07),white,Vector3(0,-.48*s,s*.37))
		form("Head",Vector3(s*.118,-.139,-.381),Vector3(.285,.203,.261),white)
		for j in 3:
			form("Head",Vector3(s*.336,-.156-j*.029,-.411+j*.03),Vector3(.442,.009,.009),white,Vector3(0,-s*.15,s*(.11-j*.13)))
		for front in [true,false]:
			var tag := ("Front" if front else "Hind")+("L" if s==-1 else "R")
			bone(tag,"Body",Vector3(s*.269,.102,-.54 if front else .617))
			bone(tag+"K",tag,Vector3(0,-.535,.093 if front else -.132))
			bone(tag+"P",tag+"K",Vector3(0,-.453,-.113 if front else .131))
			form(tag,Vector3(0,-.195,.032 if front else -.046),Vector3(.345,.823,.451) if front else Vector3(.398,.877,.57),pelts[1],Vector3(-.16 if front else .23,0,0))
			form(tag+"K",Vector3(0,-.191,-.041 if front else .077),Vector3(.221,.667,.238),pelts[1],Vector3(.22 if front else -.32,0,0))
			form(tag+"P",Vector3(0,-.015,-.062),Vector3(.263,.236,.358),white)
			for j in [-1,0,1]:
				form(tag+"P",Vector3(j*.079,-.053,-.178),Vector3(.111,.147,.177),white)
			form(tag+"K",Vector3(0,-.351,-.092 if front else .117),Vector3(.24,.073,.254),light)
	form("Head",Vector3(0,-.081,-.492),Vector3(.165,.1,.081),ink)
	for s in [-1,1]:
		form("Head",Vector3(.067*s,-.194,-.487),Vector3(.143,.019,.028),ink,Vector3(0,.33*s,-.285*s))
		form("Head",Vector3(s*.176,.039,-.41),Vector3(.024,.024,.019),white)
		for j in 3:
			form("Head",Vector3(s*(.182+j*.018),-.112-j*.027,-.495+j*.009),Vector3(.018,.015,.014),ink)
	kit.one(parts.Neck,"ring",Vector3(0,.12,-.175),Vector3(.84,.84,.88),Vector3(1.,0,0))
	kit.one(parts.Neck,"shard",Vector3(0,.48,-.038),Vector3(.111,.21,.12),Vector3(1.1,0,0))
	for i in 10:
		var tag := "Tail"+str(i)
		bone(tag,"Body" if i==0 else "Tail"+str(i-1),Vector3(0,.13,.914) if i==0 else Vector3(0,0,.155))
		var w := .177-.006*i
		form(tag,Vector3(0,0,.066),Vector3(w,w,.255),light if i in [7,9] else (ink if i%2==0 else white))
	rig.reset_bone_poses()
	clips()
	aura = form("Body",Vector3.ZERO,Vector3(1.86,2.2,3.66),shield_material())
	aura.visible = false
	steps = sparks(51,.5)
	power_fx = sparks(126,.69)
	power_fx.position.y = .77
	shadow = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(1.9,3.25)
	shadow.mesh = plane
	var shade := ShaderMaterial.new()
	shade.shader = Shader.new()
	shade.shader.code = "shader_type spatial; render_mode unshaded,blend_mix,depth_draw_never;void fragment(){ALBEDO=vec3(.002,.005,.012);ALPHA=.69*(1.-smoothstep(.11,.51,length(UV-.5)));}"
	shadow.material_override = shade
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shadow)

func shield_material() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = "shader_type spatial; render_mode unshaded,blend_add,depth_draw_never; void fragment(){float v=pow(1.0-max(dot(NORMAL,VIEW),0.),2.4);ALBEDO=vec3(.09,.74,1.5);ALPHA=.045+v*.86;}"
	return mat

func sparks(count: int,life: float) -> GPUParticles3D:
	var fx := GPUParticles3D.new()
	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mat.emission_box_extents = Vector3(.32,.065,.6)
	mat.direction = Vector3(0,.3,1)
	mat.spread = 22
	mat.gravity = Vector3(0,-1.3,0)
	mat.initial_velocity_min = 1.3
	mat.initial_velocity_max = 4.
	mat.scale_min = .018
	mat.scale_max = .067
	fx.amount = count
	fx.lifetime = life
	fx.process_material = mat
	fx.draw_pass_1 = kit.models.shard
	fx.material_override = light
	fx.emitting = false
	add_child(fx)
	fx.position.y = .12
	return fx

func clips() -> void:
	anim.name = "Clips"
	add_child(anim)
	var lib := AnimationLibrary.new()
	var machine := AnimationNodeStateMachine.new()
	for i in CLIPS.size():
		var title: String = CLIPS[i]
		var a := Animation.new()
		a.length = LENGTHS[i]
		a.loop_mode = Animation.LOOP_NONE if title in ["hurt","land","fall","jump"] else Animation.LOOP_LINEAR
		var track := a.add_track(Animation.TYPE_POSITION_3D)
		a.track_set_path(track,"Bones:Body")
		for j in 17:
			var u := j/16.
			var y := .026*sin(TAU*u)
			if title in ["run","walk","sprint","left","right"]:
				y = .083*sin(TAU*u-.34)-.043
			if title=="slide":
				y = -.44
			if title=="land":
				y = -.21*sin(PI*u)
			if title=="fall":
				y = -.65*smoothstep(.0,.65,u)
			a.position_track_insert_key(track,u*a.length,Vector3(0,1.03+y,0))
		for tag in parts:
			track = a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(track,NodePath("Bones:"+tag))
			for j in 17:
				a.rotation_track_insert_key(track,a.length*j/16.,Quaternion.from_euler(pose(tag,title,j/16.)))
		lib.add_animation(title,a)
		var clip := AnimationNodeAnimation.new()
		clip.animation = title
		machine.add_node(title,clip,Vector2(i%4,i/4)*220)
	for first in CLIPS:
		for last in CLIPS:
			if first!=last:
				var blend := AnimationNodeStateMachineTransition.new()
				blend.xfade_time = .095
				blend.reset = true
				machine.add_transition(first,last,blend)
	anim.add_animation_library("",lib)
	add_child(tree)
	tree.anim_player = tree.get_path_to(anim)
	tree.tree_root = machine
	tree.active = true
	state = tree.get("parameters/playback")
	state.start("idle")
	active = "idle"

func pose(tag: String,title: String,u: float) -> Vector3:
	var p := TAU*u
	var stride := 1. if title in ["run","left","right","sprint"] else (.49 if title=="walk" else 0.)
	var turn := 1. if title=="left" else (-1. if title=="right" else 0.)
	if tag=="Body":
		return Vector3(.22*sin(u*TAU) if title=="jump" else (-.23*sin(u*PI) if title=="hurt" else .097*stride*cos(p)),turn*.22,1.49*smoothstep(0,.69,u) if title=="fall" else turn*.14)
	if tag=="Head" or tag=="Neck":
		return Vector3(-.33 if title=="slide" else (.18 if title=="victory" else -.052*stride*cos(p)),turn*.14+(.11*sin(p) if title=="idle" else 0.),.04*sin(p))
	if tag.begins_with("Tail"):
		var j := float(tag.trim_prefix("Tail"))
		return Vector3((.42 if title!="victory" else -.39) if j==0 else -.09+.08*sin(p-j*.41),(.31 if j==0 else .104)*sin(p-j*.43+.8),0)
	var front := tag.begins_with("Front")
	var knee := tag.ends_with("K")
	var paw := tag.ends_with("P")
	var q := p+(0. if front else PI)+((PI if title=="walk" else .95) if "L" in tag else 0.)
	var fold := maxf(0,sin(q))
	var a := stride*(.72*cos(q)+.16*fold)
	if knee:
		a = stride*(-1.06 if front else .92)*fold
	if paw:
		a = stride*(.45*fold-.32*cos(q))
	if title in ["slide","jump"]:
		a = (.89 if front else -.84)*(1. if not knee and not paw else (-1.13 if knee else .27))
		if title=="slide":
			a *= 1.23
	if title=="victory" and front and "L" in tag:
		a = (-.72 if knee else .56)+.16*sin(p)
	return Vector3(a,0,0)

func update(r: Runner,mode: String,dt: float) -> void:
	elapsed += dt
	shadow.position.y = .055-r.height
	shadow.scale = Vector3.ONE*(1.+r.height*.12)
	var title := "idle"
	if mode=="over":
		title = "fall"
	elif mode=="play":
		var steer := r.lane*Route.WIDTH-r.lateral
		if r.grace>1.05:
			title = "hurt"
		elif r.height>0:
			title = "jump"
		elif r.slide>0:
			title = "slide"
		elif r.landing>0:
			title = "land"
		elif absf(steer)>.18:
			title = "left" if steer<0 else "right"
		else:
			title = "sprint" if r.times[2]>0 else ("walk" if r.speed<7 else "run")
	elif mode=="stats":
		title = "victory"
	if title!=active:
		state.travel(title)
		active = title
	for eye in blink:
		eye.scale.y = .007 if fmod(elapsed,4.)<.105 else .075
	aura.visible = r.times[0]>0 and mode=="play"
	steps.emitting = mode=="play" and r.height==0 and Profile.settings.particles>0
	power_fx.emitting = mode=="play" and (r.times[0]+r.times[1]+r.times[2]+r.times[3]+r.times[4])>0. and Profile.settings.particles>0
