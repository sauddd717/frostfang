class_name Chase
extends Camera3D

var lateral := 0.
var velocity := 0.
var roll := 0.
var impact := 0.
var phase := 0.
var previous := ""
var menu_pan := 0.

func follow(r: Runner,mode: String,dt: float,snap: bool=false) -> void:
	phase += dt
	var a := Profile.settings
	var d := r.distance
	var p := Route.point(d,r.lateral,r.height,d)
	var playing := mode in ["play","over","pause"]
	var rate: float = [6.,9.,14.][a.follow]
	var goal := r.lateral*.64
	var step := minf(dt,.05)
	velocity += ((goal-lateral)*rate*rate-velocity*rate*1.85)*step
	lateral += velocity*step
	if snap:
		lateral = goal
		velocity = 0.
		roll = 0.
		impact = 0.
	var pos := Route.point(d-5.34,lateral,3.08+r.height*.21,d)
	var target := Route.point(d+6.,r.lateral*.41,1.15+r.height*.2,d)
	var field := 62.
	if not playing:
		var angle := Route.yaw(d)
		var orbit := sin(phase*.24)*.21 if a.motion else 0.
		pos = p+Vector3(-3.38,1.56,-3.75).rotated(Vector3.UP,angle+orbit)
		target = p+Vector3(1.25,1.31,-.71).rotated(Vector3.UP,angle)
		field = 43.
		if mode=="portrait":
			pos = p+Vector3(-2.14,1.44,-3.92).rotated(Vector3.UP,angle)
			target = p+Vector3(0,1.,-.32).rotated(Vector3.UP,angle)
	elif a.motion:
		field += clampf((r.speed-10)*.71,0,12)
	if playing and mode!="over" and a.shake and impact>0:
		pos += Vector3(sin(phase*116),cos(phase*133),0)*impact
	impact = maxf(impact-dt*.45,0)
	roll = lerpf(roll,clampf((Route.yaw(d+8)-Route.yaw(d))*.18-velocity*.004,-.077,.077) if a.motion and playing else 0.,1-exp(-dt*6.))
	position = pos
	look_at(target)
	rotate_object_local(Vector3.BACK,roll)
	fov = field if snap else lerpf(fov,field,1.-exp(-dt*7.))
	previous = mode
