class_name Runner
extends RefCounted

signal event(kind: String)
const POWERS := ["Shield","Magnet","Sprint","Time warp","Spirit dash"]
const COST := [30,20,28,24,16]
const ACTIVE := [5.0,7.0,4.0,4.5,1.6]
const COOLDOWN := [13.0,12.0,10.0,14.0,5.0]
var distance := 0.0
var lane := 0
var lateral := 0.0
var height := 0.0
var vertical := 0.0
var slide := 0.0
var grace := 0.0
var landing := 0.0
var speed := 0.0
var health := 5
var energy := 75.0
var crystals := 0
var bonus := 0
var chain := 0
var highest := 0
var combo_time := 0.0
var power := 0
var times := PackedFloat32Array([0,0,0,0,0])
var cooldown := PackedFloat32Array([0,0,0,0,0])
var leap_buffer := 0.0
var protected_hits := 0

func score() -> int:
	return floori(distance*4.0) + bonus

func multiplier() -> int:
	return mini(5,1+chain/6)

func command(action: String) -> void:
	if health <= 0:
		return
	match action:
		"left","right":
			lane = clampi(lane + (1 if action=="right" else -1),-1,1)
		"jump":
			leap_buffer = .14
		"slide":
			if height > 0:
				vertical = -14
			slide = .82
			leap_buffer = 0
		"cycle":
			power = (power+1)%5
			event.emit("menu")
		"ability":
			if cooldown[power] <= 0 and energy >= COST[power]:
				energy -= COST[power]
				times[power] = ACTIVE[power]
				cooldown[power] = COOLDOWN[power]
				event.emit("power"+str(power))
			else:
				event.emit("deny")

func tick(dt: float) -> void:
	if health <= 0:
		return
	for i in 5:
		times[i] = maxf(0,times[i]-dt)
		cooldown[i] = maxf(0,cooldown[i]-dt)
	energy = minf(100,energy+dt*3.1)
	speed = minf(21,10.6+distance*.008) * (1.32 if times[2]>0 else 1.0) * (.55 if times[3]>0 else 1.0)
	distance += dt*speed
	lateral = move_toward(lateral,lane*Route.WIDTH,dt*12.8)
	grace = maxf(0,grace-dt)
	slide = maxf(0,slide-dt)
	landing = maxf(0,landing-dt)
	combo_time = maxf(0,combo_time-dt)
	if combo_time==0:
		chain = 0
	if leap_buffer>0 and height<=0:
		vertical = 9.1
		leap_buffer = 0
		slide = 0
		event.emit("jump")
	leap_buffer -= dt
	if height>0 or vertical>0:
		vertical -= 23*dt
		height = maxf(0,height+vertical*dt)
		if height==0:
			landing = .15
			vertical = 0
			event.emit("land")

func collect() -> void:
	crystals += 1
	chain += 1
	highest = maxi(chain,highest)
	combo_time = 4.8
	energy = minf(100,energy+2)
	bonus += 25*multiplier()
	event.emit("gem")

func collide(kind: int) -> void:
	if grace>0 or health<=0:
		return
	if (kind in Route.LEAP and height>.72) or (kind in Route.DUCK and slide>0 and height<.1):
		return
	if times[0]>0 or (times[4]>0 and kind not in [2,3]):
		protected_hits += 1
		bonus += 40
		event.emit("guard")
		return
	health -= 1
	chain = 0
	grace = 1.35
	event.emit("hit" if health>0 else "end")
