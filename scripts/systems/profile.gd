extends Node

signal unlocked(title: String)
const DEFAULT_KEYS := {"left":KEY_A,"right":KEY_D,"jump":KEY_SPACE,"slide":KEY_S,"ability":KEY_SHIFT,"cycle":KEY_Q}
const DEFAULT_PAD := {"left":13,"right":14,"jump":0,"slide":1,"ability":2,"cycle":10}
const BADGES := ["First light","Gem keeper","Lost sanctum","Cloud runner","Into the deep","Full orbit","Untouchable","Echoes"]
const GOALS := ["Collect a crystal","Collect 100 crystals in total","Reach the temple","Reach the sky islands","Reach the caverns","Travel 1,440 m in one run","Block a collision","Chain 24 crystals"]
const DEFAULT := {"preset":2,"display":0,"resolution":1,"vsync":1,"cap":3,"scale":3,"shadows":2,"aa":1,"ao":1,"ssr":0,"fog":1,"glow":1,"particles":2,"motion":1,"shake":1,"fsr":0,"follow":1,"vibration":1,"deadzone":2,"master":8,"music":5,"effects":7,"ambience":6,"skin":0}
const MAXVAL := {"preset":3,"display":2,"resolution":4,"vsync":1,"cap":5,"scale":4,"shadows":3,"aa":3,"ao":1,"ssr":1,"fog":1,"glow":1,"particles":3,"motion":1,"shake":1,"fsr":1,"follow":2,"vibration":1,"deadzone":5,"master":10,"music":10,"effects":10,"ambience":10,"skin":2}
const STATS := {"best":0,"longest":0,"total":0,"gems":0,"runs":0,"xp":0,"daily":0,"day":0}
var settings := DEFAULT.duplicate()
var stats := STATS.duplicate()
var keys := DEFAULT_KEYS.duplicate()
var pad := DEFAULT_PAD.duplicate()
var medals: Array[int] = []
var path := "user://profile.json"
var temporary := false

func _ready() -> void:
	temporary = "--benchmark" in OS.get_cmdline_user_args() or "--smoke-test" in OS.get_cmdline_user_args() or "--qa" in OS.get_cmdline_user_args() or "--capture" in OS.get_cmdline_user_args() or "--film" in OS.get_cmdline_user_args()
	if not temporary:
		read_disk()

func level() -> int:
	return 1+int(sqrt(stats.xp/150.0))

func award(i: int) -> void:
	if not medals.has(i):
		medals.append(i)
		unlocked.emit(BADGES[i])

func finish(r: Runner,daily: bool,key: int) -> void:
	stats.runs += 1
	stats.xp += int(r.distance*.6)+r.crystals*4
	stats.total += int(r.distance)
	stats.gems += r.crystals
	stats.longest = maxi(stats.longest,int(r.distance))
	stats.best = maxi(stats.best,r.score())
	if daily:
		stats.daily = maxi(stats.daily if stats.day==key else 0,r.score())
		stats.day = key
	if stats.gems>=100:
		award(1)
	if r.protected_hits>0:
		award(6)
	if r.highest>=24:
		award(7)
	save()

func save() -> bool:
	if temporary:
		return true
	var data := {"v":1,"stats":stats,"settings":settings,"medals":medals,"keys":keys,"pad":pad}
	var file := FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not file:
		return false
	file.store_string(JSON.stringify(data))
	file.flush()
	file.close()
	if not valid(path+".tmp"):
		return false
	var dst := ProjectSettings.globalize_path(path)
	if valid(path):
		if DirAccess.copy_absolute(dst,dst+".bak") != OK:
			return false
	return DirAccess.rename_absolute(dst+".tmp",dst)==OK

func valid(p: String) -> bool:
	if not FileAccess.file_exists(p):
		return false
	var f := FileAccess.open(p,FileAccess.READ)
	if not f or f.get_length()>32768:
		return false
	var parser := JSON.new()
	if parser.parse(f.get_as_text())!=OK:
		return false
	var d: Variant = parser.data
	if not d is Dictionary or d.get("v")!=1 or not d.get("medals") is Array:
		return false
	for group in ["stats","settings","keys","pad"]:
		if not d.get(group) is Dictionary:
			return false
		var schema: Dictionary = {"stats":STATS,"settings":DEFAULT,"keys":DEFAULT_KEYS,"pad":DEFAULT_PAD}[group]
		for k in schema:
			var x: Variant = d[group].get(k)
			if typeof(x) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(x) or x<0 or x!=floor(x):
				return false
			if x>MAXVAL.get(k,9999999999) or (group=="pad" and x>31) or (group=="keys" and x>536870911):
				return false
	for i in d.medals:
		if typeof(i) not in [TYPE_FLOAT,TYPE_INT] or i<0 or i>=BADGES.size():
			return false
	return true

func read_disk() -> bool:
	for p in [path,path+".tmp",path+".bak"]:
		if not valid(p):
			continue
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(p))
		for group in ["stats","settings","keys","pad"]:
			var dest: Dictionary = get(group)
			for key in dest:
				dest[key] = int(d[group][key])
		medals.clear()
		for i in d.medals:
			medals.append(int(i))
		settings.skin = mini(settings.skin,mini(2,level()-1))
		return true
	return false
