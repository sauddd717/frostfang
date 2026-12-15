class_name Sector
extends Node3D

const UP := Vector3.UP
var kit: Palette
var index := -999
var start := 0.
var zone := 0
var guide := 0
var rng := RandomNumberGenerator.new()
var batches: Dictionary = {}
var groups: Dictionary = {}
var gems: Array[Node3D] = []
var hazards: Array[Node3D] = []
var beacons: Array[OmniLight3D] = []
var pattern: Array[Vector2i]
var checked := false

func init(assets: Palette) -> void:
	kit = assets
	for j in 7:
		var gem := Node3D.new()
		add_child(gem)
		gems.append(gem)
		kit.one(gem,"shard",Vector3.ZERO,Vector3(.46,.74,.46))
		kit.one(gem,"ring",Vector3.ZERO,Vector3(.58,.12,.89),Vector3(PI/2,0,0))
	for j in 2:
		var lamp := OmniLight3D.new()
		lamp.omni_range = 6.3
		lamp.light_color = Color("ffaf48")
		lamp.light_energy = 3.4
		lamp.distance_fade_enabled = true
		lamp.distance_fade_begin = 21
		lamp.distance_fade_length = 11
		add_child(lamp)
		beacons.append(lamp)
		var h := Node3D.new()
		add_child(h)
		hazards.append(h)

func pt(d: float,x: float=0.,y: float=0.) -> Vector3:
	return Route.point(start+d,x,y,start)

func put(k: String,p: Vector3,sz: Vector3,rot:=Vector3.ZERO) -> void:
	if not batches.has(k):
		batches[k] = []
	batches[k].append(Transform3D(Basis.from_euler(rot).scaled_local(sz),p))

func flush() -> void:
	for k in groups:
		groups[k].visible = false
	for k in batches:
		if not groups.has(k):
			var node := MultiMeshInstance3D.new()
			add_child(node)
			node.multimesh = MultiMesh.new()
			node.multimesh.transform_format = MultiMesh.TRANSFORM_3D
			node.multimesh.mesh = kit.models[k]
			node.material_override = kit.mats[k]
			if k in ["leaf","bud","bloom","frond","tile","sun","orb","fire","jets","halo"]:
				node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if k in ["leaf","bud","bloom","fire","orb"]:
				node.visibility_range_end = 62.
				node.visibility_range_end_margin = 6.
			groups[k] = node
		var node: MultiMeshInstance3D = groups[k]
		node.visible = true
		var count: int = batches[k].size()
		var mm := node.multimesh
		if mm.instance_count<count:
			mm.instance_count = count+4
		mm.visible_instance_count = count
		for j in count:
			mm.set_instance_transform(j,batches[k][j])
	batches.clear()

func build(i: int,key: int) -> void:
	index = i
	start = i*Route.LENGTH
	zone = Route.biome(i)
	rng.seed = hash(Vector2i(i,key+700))
	checked = false
	pattern = Route.pattern(i,key)
	guide = Route.safe(i,key)
	for j in 7:
		gems[j].visible = i>=0
		gems[j].position = pt(6+j*3,guide*Route.WIDTH,1.0)
	for j in 2:
		var h := hazards[j]
		h.visible = j<pattern.size()
		for child in h.get_children():
			child.free()
		if h.visible:
			h.transform = Transform3D(Basis(UP,Route.yaw(start+15)),pt(15,pattern[j].x*Route.WIDTH,0))
			trap(h,pattern[j].y)
	road()
	scenery()
	flush()

func road() -> void:
	for j in 15:
		var d := 1.+2*j
		var angle := Route.yaw(start+d)
		var rot := Vector3(0,angle,0)
		var curve := Route.yaw(start+d+1)-Route.yaw(start+d-1)
		var len_z := 2./cos(angle)
		for lane in range(-1,2):
			if j==7 and (Vector2i(lane,3) in pattern or Vector2i(lane,2) in pattern):
				continue
			var off := lane*Route.WIDTH
			var k := ["stone","paver","paver","slate"][rng.randi()%4] as String
			if zone==3:
				k = "ice"
			put(k,pt(d,off,-.225),Vector3(2.59,.45,len_z+off*curve+.09),rot)
			put("ink",pt(d,off,-.78),Vector3(2.61,.75,len_z+off*curve+.22),rot)
		for side in [-1,1]:
			var x: float = side*4.14
			put("slate",pt(d,x,-.21),Vector3(.52,.7,len_z+curve*x+.14),rot)
			put("brass",pt(d,side*3.81,.017),Vector3(.049,.045,len_z+curve*x+.12),rot)
			if j%2==0:
				put("tile",pt(d,x,.17),Vector3(.215,.06,.215),Vector3(0,angle+.78,0))
			if j%4==0:
				put("drum",pt(d,side*3.65,-4.13),Vector3(1.17,6.7,1.85),rot)
				put("cap",pt(d,side*3.65,-1.55),Vector3(1.31,.21,2.1),rot)
	for j in 2:
		var d := 3.+j*15.
		for side in [-1,1]:
			var p := pt(d,side*4.13,.14)
			lantern(p)
			if side==1-j*2:
				beacons[j].position = p+Vector3(-side*.45,1.51,0)
	for j in 5:
		var d := 2.5+6*j
		put("brass",pt(d,0,.014),Vector3(.35,.025,.35),Vector3(0,Route.yaw(start+d)+PI*.25,0))

func lantern(p: Vector3) -> void:
	put("drum",p+UP*.42,Vector3(.49,.85,.49))
	put("cap",p+UP*.16,Vector3(.55,.105,.55))
	put("cap",p+UP*.91,Vector3(.74,.16,.74))
	put("lamp",p+UP*1.3,Vector3(.59,.68,.59))
	for n in 4:
		var dir := Vector3.RIGHT.rotated(UP,n*PI*.5+PI*.25)
		put("ink",p+UP*1.3+dir*.31,Vector3(.046,.7,.046))
	put("roof",p+UP*1.88,Vector3(.92,.61,.92))
	put("fire",p+UP*2.22,Vector3(.09,.27,.09))

func plant(p: Vector3,size: float,tree: bool) -> void:
	if tree:
		var tilt := rng.randf_range(-.27,.27)
		put("pole",p+UP*size*.5,Vector3(.095,1.04,.095)*size,Vector3(0,0,tilt))
		p += Vector3(-sin(tilt),cos(tilt)*1.01,0)*size
	for n in (13 if tree else 10):
		var yaw := n*2.4+rng.randf()*.28
		var pitch := rng.randf_range(-.48,.41)
		var s := size*rng.randf_range(.42,.74) if tree else size*rng.randf_range(.64,1.27)
		var key := "frond" if tree else ("bud" if n%4==1 else "leaf")
		if not tree and n>7:
			key = "bloom" if int(size*10)%3==0 else "bud"
			pitch = -.94
			s *= .76
		put(key,p,Vector3(1.,1.,1.)*s,Vector3(pitch,yaw,.12))

func spire(p: Vector3,s: float) -> void:
	for j in 5:
		var w := (1.-.155*j)*s
		put("drum",p+UP*s*.16,Vector3(w,.36*s,w))
		put("cap",p+UP*s*.35,Vector3(w*1.1,s*.05,w*1.1))
		for k in 6:
			var a := k*TAU/6
			put("sun",p+UP*s*.18+Vector3.BACK.rotated(UP,a)*w*.54,Vector3(.035,.18,.035)*s,Vector3(0,a,0))
		p += UP*.36*s
	put("roof",p+UP*s*.29,Vector3(.44,.61,.44)*s)
	put("fire",p+UP*s*.63,Vector3(.06,.17,.06)*s)

func sentinel(p: Vector3,angle: float) -> void:
	# Twin feline guardians with a carved headdress and an inlaid solar disk.
	var basis := Basis(UP,angle)
	var rot := Vector3(0,angle,0)
	put("drum",p-UP*1.8,Vector3(5.2,4,5.2))
	put("cap",p+UP*.24,Vector3(5.4,.34,5.4))
	put("rock",p+UP*3.4,Vector3(3.1,7.2,3.4),rot)
	put("cap",p+UP*5.9,Vector3(3.4,.46,3.4))
	put("rock",p+UP*7.4,Vector3(3.95,3.85,3.75),rot)
	put("slate",p+basis*Vector3(0,6.95,1.64),Vector3(1.91,1,1.05),rot)
	put("halo",p+basis*Vector3(0,7.92,-1.6),Vector3(6.4,.8,6.4),Vector3(PI/2,angle,0))
	for s in [-1,1]:
		put("post",p+basis*Vector3(s*.98,2.36,1.24),Vector3(1.1,4.32,1.1),rot)
		put("stone",p+basis*Vector3(s*.98,.81,1.91),Vector3(1.32,.86,1.72),rot)
		put("roof",p+basis*Vector3(s*1.38,8.86,0),Vector3(1.45,2.68,1.45),rot)
		put("sun",p+basis*Vector3(s*.86,7.8,1.59),Vector3(.77,.17,.42),Vector3(0,angle,s*.29))

func scenery() -> void:
	for side in [-1,1]:
		for j in 10:
			var d := j*3.+rng.randf()
			var p := pt(d,side*rng.randf_range(4.85,6.),-.32)
			if zone!=2 or j%3==0:
				put("moss" if zone<2 else "cliff",p-UP*.5,Vector3(2.2,1.45,3.4))
				plant(p,rng.randf_range(.74,1.73),false)
			if zone>=2 or j%3==1:
				for n in 4:
					var size := rng.randf_range(.55,1.96)*(2.6 if zone==3 else 1.)
					put("opal" if n%2 else "shard",p+UP*size*.28+Vector3(0,0,n*.41),Vector3(.36,1.2,.36)*size,Vector3(rng.randf()-.5,0,-side*rng.randf()*.63))
		for j in 5:
			var d := j*6.+rng.randf()*2.
			var p := pt(d,side*rng.randf_range(10.,15.),-5.)
			if zone!=2:
				put("cliff",p-UP*1.,Vector3(9,10,10))
				if zone==0 or (zone==1 and j%2==0):
					plant(p,rng.randf_range(7.,12.),true)
					plant(p+Vector3(side*6,0,1),rng.randf_range(7.,16.),true)
				if zone==3:
					put("cliff",p+UP*10,Vector3(9.,22.,11.))
					put("cliff",pt(d,side*5,14),Vector3(15,9,16))
					if j==2 and side==1-2*posmod(index,2):
						put("jets",pt(d,side*6.1,3.2),Vector3(1.45,14.,3.2),Vector3(0,Route.yaw(start+d),0))
					put("opal",pt(d,side*5,9),Vector3(2.1,6,2.1))
			if (zone==1 or j==4) and zone!=3:
				var h := rng.randf_range(3.,10.)
				var base := pt(d,side*6.6,-1.)
				put("post",base+UP*h*.5,Vector3(1.34,h,1.34))
				for y in [.17,.81,.96]:
					put("cap",base+UP*h*y,Vector3(1.62,.2,1.62))
				put("drum",base+UP*h,Vector3(1.79,.5,1.79))
		var isle := pt(16,side*rng.randf_range(22.,38.),rng.randf_range(1.,7.) if zone==2 else -4.)
		put("cliff",isle-UP*8,Vector3(21,18,19))
		put("moss",isle,Vector3(17,3,16))
		put("jets",isle+Vector3(-side*6.6,-12.,4.),Vector3(3.6,26,2.9))
		if zone<3:
			if (index+side)%3==0 or zone==1:
				spire(isle,rng.randf_range(5.,10.))
			else:
				plant(isle,9.,true)
				plant(isle+Vector3(4,0,2),6.,true)
			if index%4==1 or (zone==1 and index%2==0):
				sentinel(pt(13,side*8.,0),-side*.57)
		if zone!=2:
			put("cliff",pt(9,side*48.,-8),Vector3(28,rng.randf_range(31.,68.),53))
	if zone==1 or posmod(index,12)==2:
		for side in [-1,1]:
			var p := pt(26,side*5.25,0)
			put("post",p+UP*4.,Vector3(1.85,9.,1.85))
			for y in [1.,6.85,7.5]:
				put("cap",p+UP*y,Vector3(2.13,.34,2.13))
		var r := Vector3(0,Route.yaw(start+26),0)
		put("slate",pt(26,0,8.55),Vector3(13,1.5,2.35),r)
		put("brass",pt(26,0,9.23),Vector3(13.65,.28,2.72),r)
		put("ring",pt(25,0,8.58),Vector3(3.,.9,3.),Vector3(PI/2,r.y,0))
		put("shard",pt(24.8,0,8.55),Vector3(.91,2.,.91))
		spire(pt(26,0,9.29),4.)

func trap(root: Node3D,kind: int) -> void:
	var anchor := Node3D.new()
	root.add_child(anchor)
	# Lane arrows point up for a leap and down for a slide. Cross means change lane.
	for side in [-1,1]:
		var direction := -1. if kind in Route.DUCK else 1.
		var y := 1.46 if kind in Route.LEAP else (1.96 if kind in Route.DUCK else 1.34)
		var x: float = side*.205 if kind in Route.LEAP or kind in Route.DUCK else 0.
		kit.one(root,"sun" if x!=0 else "warn",Vector3(x,y,1.06),Vector3(.13,.68,.1),Vector3(0,0,side*direction*.78))
		kit.one(root,"warn",Vector3(side*1.12,.05,1.13),Vector3(.068,.055,2.45))
	match kind:
		0:
			kit.one(anchor,"bark",Vector3(0,.45,0),Vector3(.87,2.27,.89),Vector3(0,0,PI*.5))
			for side in [-1,1]:
				kit.one(anchor,"cap",Vector3(side*.88,.45,0),Vector3(.94,.17,.94),Vector3(0,0,PI*.5))
				kit.one(anchor,"leaf",Vector3(side*.51,.72,.1),Vector3.ONE*.64,Vector3(0,side*.9,0))
		1:
			kit.one(anchor,"post",Vector3(0,1.55,0),Vector3(1.81,3.1,1.81),Vector3(.06,.02,.1))
			kit.one(anchor,"cap",Vector3(0,2.68,0),Vector3(1.94,.27,1.94))
			kit.one(anchor,"rock",Vector3(-.69,3.35,0),Vector3(1.21,1.35,1.72))
		2,3:
			if kind==2:
				kit.one(anchor,"slate",Vector3(0,-.21,0),Vector3(2.56,.42,2.55))
			for z in [-1,1]:
				kit.one(root,"warn",Vector3(0,.05,z*1.31),Vector3(2.24,.08,.15))
		4:
			for j in 4:
				kit.one(anchor,"slate",Vector3(0,.4+j*.79,0),Vector3(2.26,.79,1.1))
				kit.one(anchor,"brass",Vector3(0,.71+j*.79,0),Vector3(2.28,.07,1.16))
		5,8:
			for side in [-1,1]:
				kit.one(anchor,"drum",Vector3(side*1.11,1.7,0),Vector3(.25,3.4,.44))
			if kind==5:
				for j in 6:
					kit.one(anchor,"warn",Vector3(0,1.13+j*.34,0),Vector3(2.12,.115,.16))
			else:
				kit.one(anchor,"slate",Vector3(0,2.08,0),Vector3(2.52,2.11,1.18))
				for j in 5:
					kit.one(anchor,"ruby",Vector3(j*.43-.86,1.16,0),Vector3(.21,.48,.21))
		6:
			kit.one(anchor,"rock",Vector3(0,1.23,0),Vector3(2.58,2.97,2.1))
			kit.one(root,"ring",Vector3(0,.056,0),Vector3(2.31,.47,2.33))
		7:
			anchor.position.y = 1.39
			kit.one(anchor,"ring",Vector3.ZERO,Vector3(2.37,1.5,2.37),Vector3(PI/2,0,0))
			for j in 4:
				kit.one(anchor,"brass",Vector3.ZERO,Vector3(.19,2.65,.37),Vector3(0,0,PI*j*.25))
			kit.one(anchor,"ruby",Vector3.ZERO,Vector3(.71,1.2,.82))
		9:
			kit.one(anchor,"stone",Vector3(0,.45,0),Vector3(2.24,.97,1.39))
			kit.one(anchor,"warn",Vector3(0,.76,0),Vector3(2.25,.08,1.41))

func update(r: Runner,t: float,playing: bool) -> void:
	var d := r.distance-start
	position.z = d
	if d< -64 or d>35:
		return
	for j in 7:
		var gem := gems[j]
		if not gem.visible:
			continue
		var ahead := 6.+3*j-d
		gem.rotation.y = t*2.55+j*.42
		gem.position.y = 1.02+.16*sin(t*3.+j)
		if playing and ahead>=-.94 and ahead<.94 and absf(r.lateral-guide*Route.WIDTH)<.98 and r.height<1.61:
			gem.visible = false
			r.collect()
		elif playing and r.times[1]>0 and ahead<7 and ahead>=-.9:
			gem.position = pt(6.+j*3,guide*Route.WIDTH,1.).lerp(pt(d,r.lateral,r.height+.76),clampf(1.-ahead/7.,0,1))
			if ahead<1.5:
				gem.visible = false
				r.collect()
	for j in pattern.size():
		var a := hazards[j].get_child(0) as Node3D
		var kind := pattern[j].y
		match kind:
			2: a.position.y = -minf(13.,pow(maxf(0,d-7.)*.29,2.))
			4: a.position.y = -3.31*(1.-smoothstep(-4.,7.,d))
			6: a.position.y = 10.*(1.-smoothstep(1.,10.,d))
			7: a.rotation.z = t*2.3
		if playing and not checked and d>=14.62 and absf(r.lateral-pattern[j].x*Route.WIDTH)<1.27:
			r.collide(kind)
	if playing and d>=14.62:
		checked = true

