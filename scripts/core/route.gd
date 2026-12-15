class_name Route
extends RefCounted

const LENGTH := 30.0
const WIDTH := 2.6
const ZONE := 12
const NAMES := ["Celestial Jungle","Forgotten Temple","Floating Kingdom","Crystal Caverns"]
const HAZARDS := ["LOG","PILLAR","FRACTURE","GAP","GATE","VEIL","BOULDER","WHEEL","ARCH","SLAB"]
const LEAP := [0,2,3,9]
const DUCK := [5,8]

# Analytic tangent keeps adjacent chunks continuous, including across the origin reset.
static func center(s: float) -> float:
	var a := fposmod(s,1440.0) * TAU / 1440.0
	return 11.0*sin(6*a) + 5.2*sin(14*a+0.6) + 4.5*tanh(2.6*sin(7*a-1.0))

static func yaw(s: float) -> float:
	return -atan((center(s+.1)-center(s-.1))*5.0)

static func point(s: float, offset: float = 0.0, height: float = 0.0, origin: float = 0.0) -> Vector3:
	return Vector3(center(s),height,origin-s) + Vector3.RIGHT.rotated(Vector3.UP,yaw(s))*offset

static func biome(i: int) -> int:
	return posmod(maxi(i,0)/ZONE,4)

# A guide lane remains open and can only move one step between rows.
# The hash is periodic in four steps, so adjacent rows can be sampled independently.
static func safe(i: int, key: int) -> int:
	if i < 2:
		return 0
	var phase := posmod(i,4)
	if phase == 0 or phase == 2:
		return 0
	return -1 if hash(Vector2i(key,i)) % 2 == 0 else 1

static func pattern(i: int, key: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if i < 1:
		return out
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(i,key))
	var free := safe(i,key)
	var a := posmod(free+2,3)-1
	var b := posmod(free+3,3)-1
	if rng.randf() < .5:
		var tmp := b
		b = a
		a = tmp
	var first := rng.randi_range(0,9)
	if i == 1:
		first = 0
	out.append(Vector2i(a,first))
	if rng.randf() < minf(.88,.15+i*.027):
		out.append(Vector2i(b,rng.randi_range(0,9)))
	return out
