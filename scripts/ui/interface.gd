class_name Interface
extends Control

const GOLD := Color("ffda92")
const WHITE := Color("f6f6f0")
const DIM := Color("aec5d8")
const AQUA := Color("79f5fd")
const BG := Color("07132aeb")
const LITE := Color("254569cc")
const MENUS := {"home":["Start run","Daily challenge","Journal","How to play","Settings","Credits","Exit game"],"pause":["Resume","Restart","How to play","Settings","Return to title"],"over":["Run again","Journal","Return to title"],"settings":["Display","Graphics","Audio","Controls & camera","Remap buttons","Back"],"stats":["Tiger skin","Achievements","Back"],"credits":["Back"],"help":["Back"],"badges":["Back"],"display":["Window mode","Window size","VSync","Frame limit","Back"],"graphics":["Preset","Render scale","FSR 1 upscaling","Directional shadows","Anti-aliasing","Ambient occlusion","Reflections","Volumetric fog","Bloom","Particles","Back"],"audio":["Master","Music","Sound effects","Ambience","Back"],"controls":["Camera follow","Camera shake","Motion effects","Vibration","Stick dead zone","Back"],"remap":["Move left","Move right","Jump","Slide","Use power","Cycle power","Reset defaults","Back"]}
const FIELDS := {"stats":["skin"],"display":["display","resolution","vsync","cap"],"graphics":["preset","scale","fsr","shadows","aa","ao","ssr","fog","glow","particles"],"audio":["master","music","effects","ambience"],"controls":["follow","shake","motion","vibration","deadzone"],"remap":["left","right","jump","slide","ability","cycle"]}
const TITLES := {"pause":"Paused","over":"Journey’s end","stats":"Journal","help":"How to play","badges":"Achievements","settings":"Settings","display":"Display","graphics":"Graphics","controls":"Controls & camera","audio":"Audio","credits":"Credits","remap":"Remap buttons"}
var mode := "load"
var time := 0.
var fade := 0.
var selected := 0
var input_pad := false
var dualsense := false
var zone := 0
var progress := 0.
var r: Runner
var new_best := false
var overlay := false
var mapping := ""
var toast := ""
var ttl := 0.
var daily := false
var fps := 0
var frame_ms := 0.
var engine_draws := 0
var ui := SystemFont.new()
var serif := SystemFont.new()
var regular := SystemFont.new()
var hitboxes: Array[Rect2] = []
var popups: Array[String] = []
var w := 1600.
var h := 900.
var center := 800.

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.font_names = ["Segoe UI","Arial","sans-serif"]
	ui.font_weight = 650
	serif.font_names = ["Georgia","Times New Roman","serif"]
	serif.font_weight = 700
	regular.font_names = ["Segoe UI","Arial","sans-serif"]

func show_page(next: String,idx: int=0) -> void:
	mode = next
	selected = idx
	hitboxes.clear()
	fade = .21
	mapping = ""
	queue_redraw()

func _process(dt: float) -> void:
	time += dt
	fade = maxf(0,fade-dt)
	ttl = maxf(0,ttl-dt)
	if ttl<=0 and not popups.is_empty():
		toast = popups.pop_front()
		ttl = 2.55
	zone = Route.biome(floori(r.distance/Route.LENGTH))
	if overlay:
		fps = int(Engine.get_frames_per_second())
		frame_ms = lerpf(frame_ms,dt*1000.,.14)
		engine_draws = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	queue_redraw()

func rect(x: float,y: float,sx: float,sy: float,c: Color) -> void:
	draw_rect(Rect2(x,y,sx,sy),c)

func txt(x: float,y: float,t: String,sz: int,c: Color=WHITE,align: int=0,font: Font=null) -> void:
	var f: Font = ui if font==null else font
	var pos := Vector2(x,y)
	if align:
		pos.x -= f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*(.5 if align==1 else 1.)
	draw_string(f,pos+Vector2(1,2),t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(0,.014,.062,.52))
	draw_string(f,pos,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)

func gradient(p: Vector2,sz: Vector2,a: Color,b: Color,vertical:=false) -> void:
	var dot := [p,p+Vector2(sz.x,0),p+sz,p+Vector2(0,sz.y)]
	draw_polygon(PackedVector2Array(dot),PackedColorArray([a,a,b,b] if vertical else [a,b,b,a]))

func star(x: float,y: float,s: float,c: Color) -> void:
	var pts := PackedVector2Array()
	for j in 8:
		pts.append(Vector2(x,y)+Vector2.RIGHT.rotated(j*PI/4.)*s*(1. if j%2==0 else .244))
	draw_colored_polygon(pts,c)

func diamond(x: float,y: float,s: float,c: Color) -> void:
	var p := Vector2(x,y)
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*s,p+Vector2.RIGHT*s*.73,p+Vector2.DOWN*s,p+Vector2.LEFT*s*.73]),c)

func prompt(k: String) -> String:
	if not input_pad:
		return OS.get_keycode_string(Profile.keys[k])
	var n: int = Profile.pad[k]
	var icon := ["Cross","Circle","Square","Triangle","Share","Guide","Options","L3","R3","L1","R1","Up","Down","Left","Right"] if dualsense else ["A","B","X","Y","View","Guide","Menu","LS","RS","LB","RB","Up","Down","Left","Right"]
	return icon[n] if n<icon.size() else "Button "+str(n)

func value(field: String) -> String:
	var a := Profile.settings
	if mode=="remap":
		return ("Press a button…" if mapping==field else OS.get_keycode_string(Profile.keys[field])+"     /     "+pad_name(field))
	if field=="deadzone":
		return str(10+5*a.deadzone)+"%"
	if field=="fsr" and a.scale>=3:
		return "Needs scale < 100%"
	if field=="resolution" and a.display!=0:
		return "Desktop"
	if field=="skin" and Profile.level()==1:
		return "Moonstone  ·  Lv 2 to unlock"
	if field in Options.LABELS:
		return Options.LABELS[field][a[field]]
	if mode=="audio":
		return str(a[field]*10)+"%"
	return "On" if a[field] else "Off"

func pad_name(field: String) -> String:
	var was := input_pad
	input_pad = true
	var result := prompt(field)
	input_pad = was
	return result

func _draw() -> void:
	w = size.x
	h = size.y
	center = w*.5
	if mode=="portrait":
		return
	if mode=="load":
		rect(0,0,w,h,Color("050e22"))
		star(center,h*.41,42+sin(time*5.)*4,GOLD)
		txt(center,h*.54,"F R O S T F A N G",36,WHITE,1,serif)
		rect(center-215,h*.62,430,3,LITE)
		rect(center-215,h*.62,430*progress,3,GOLD)
		txt(center,h*.69,"Building the causeway     %d%%"%int(progress*100),20,DIM,1)
		return
	if mode=="play":
		hud()
	elif mode=="home":
		home()
	else:
		page()
	if ttl>0 and mode in ["play","over","stats"]:
		var y := h*.22+maxf(0,ttl-2.35)*75
		gradient(Vector2(center-260,y-42),Vector2(260,62),Color("06172a00"),BG)
		gradient(Vector2(center,y-42),Vector2(260,62),BG,Color("06172a00"))
		txt(center,y,toast,24,GOLD,1)
	if overlay:
		var used := Performance.get_monitor(Performance.MEMORY_STATIC)
		var msg := "    Static %.0f MiB"%(used/1048576.) if used>0 else ""
		var a := Profile.settings
		rect(31,h*.31-31,318,125,BG)
		txt(49,h*.31,"%d FPS    %.2f ms"%[fps,frame_ms],21,AQUA)
		txt(49,h*.31+27,"%d draws    %d objects"%[engine_draws,int(Performance.get_monitor(Performance.OBJECT_COUNT))],18)
		txt(49,h*.31+56,Options.PRESETS[a.preset]+msg,18)
		txt(49,h*.31+80,"F3    Performance",16,DIM)
	if fade>0. and Profile.settings.motion:
		rect(0,0,w,h,Color(.01,.03,.075,fade*1.45))

func home() -> void:
	gradient(Vector2.ZERO,Vector2(w*.63,h),Color("020917fe"),Color("04122600"))
	gradient(Vector2(0,h*.76),Vector2(w,h*.24),Color("02122a00"),Color("030919d8"),true)
	var x := maxf(86.,w*.066)
	var top := (h-900.)*.5
	star(x+15,top+104,19,AQUA)
	txt(x+50,top+111,"S A U D    A L S A H L I",17,DIM)
	var y := top+222+sin(time*.99)*2.
	txt(x-6,y,"FROSTFANG",84,Color("fff0cb"),0,serif)
	rect(x,y+38,94,1.5,GOLD)
	txt(x+116,y+46,"T H E   L O S T   T E M P L E",21,GOLD)
	rect(x+439,y+38,100,1.5,GOLD)
	menu(x,top+345,400,61)
	txt(x,h-53,"LV %02d     /     %d XP      •      BEST   %06d"%[Profile.level(),Profile.stats.xp,Profile.stats.best],18,DIM)
	txt(w-68,h-53,"V  1.0.0",16,DIM,2)

func menu(x: float,y: float,width: float,spacing: float) -> void:
	hitboxes.clear()
	var items: Array = MENUS[mode]
	for i in items.size():
		var line := y+i*spacing
		var focus := i==selected
		var box := Rect2(x,line,width,spacing-4)
		hitboxes.append(box)
		if focus:
			gradient(box.position,box.size,Color("2b6575ed"),Color("21537357"))
			rect(x,line,3,spacing-4,GOLD)
			star(x+25,line+box.size.y*.5,10+sin(time*4.)*1.8,GOLD)
		elif mode!="home":
			rect(x,line+spacing-4,width,1,Color("21405d"))
		var text_y := line+spacing*.5+6.
		txt(x+47,text_y,items[i],26 if mode=="home" else 23,GOLD if focus else WHITE)
		if i<FIELDS.get(mode,[]).size():
			var val := value(FIELDS[mode][i])
			txt(x+width-25,text_y,"‹    "+val+"    ›" if focus else val,21,AQUA if focus else DIM,2)

func page() -> void:
	var x := center-414
	var top := (h-900)*.5+66
	var side := mode in ["over","pause"]
	if side:
		x = 103
		gradient(Vector2.ZERO,Vector2(w*.61,h),Color("020917fd"),Color("020b1900"))
	else:
		rect(0,0,w,h,Color("020817a6"))
		rect(x-64,top-34,956,841,Color("08162bf5"))
		rect(x-64,top-34,956,2,Color("bd9e68"))
	star(x+12,top+34,15,GOLD)
	txt(x+44,top+41,"F R O S T F A N G",17,DIM)
	txt(x,top+123,TITLES[mode],53,WHITE,0,serif)
	var y := top+165
	var base := y
	var step := 50.
	match mode:
		"over","pause":
			txt(x,y+67,"%06d"%r.score(),61,GOLD)
			txt(x,y+112,"%d m      /      %d crystals      /      %d best chain"%[int(r.distance),r.crystals,r.highest],22,WHITE)
			txt(x,y+158,"New personal best" if new_best and mode=="over" else "Personal best     %06d"%Profile.stats.best,23,AQUA)
			base += 211
			step = 62
		"stats":
			var stats := Profile.stats
			for line in [["Level","%d     /     %d XP"%[Profile.level(),stats.xp]],["Personal best","%06d"%stats.best],["Longest run","%d m"%stats.longest],["Total distance","%d m"%stats.total],["Crystals","%d"%stats.gems],["Completed runs","%d"%stats.runs],["Last daily best","%06d"%stats.daily]]:
				txt(x+12,base+27,line[0],22,DIM)
				txt(x+799,base+27,line[1],22,AQUA,2)
				base += 49
			base += 27
		"badges":
			for i in Profile.BADGES.size():
				var c := GOLD if i in Profile.medals else DIM
				diamond(x+17,base+18,11,c)
				txt(x+42,base+26,Profile.BADGES[i],23,c)
				txt(x+810,base+26,Profile.GOALS[i],21,DIM,2,regular)
				base += 60
			base += 20
		"credits":
			for pair in [["Direction & development","Saud Alsahli"],["Engine","Godot 4.8  /  Forward+"],["Implementation","AI-assisted with OpenAI Codex"],["Sound & models","Original procedural assets"],["License","MIT  •  see notices in the release"]]:
				txt(x,base+49,pair[0],23,DIM)
				txt(x+806,base+49,pair[1],23,WHITE,2)
				base += 71
			base += 81
		"help":
			for line in [["Move between lanes",prompt("left")+"   /   "+prompt("right")],["Jump over logs, gaps and slabs",prompt("jump")],["Slide under red beams and arches",prompt("slide")],["Activate power",prompt("ability")],["Switch power",prompt("cycle")],["Pause","Options / Menu" if input_pad else "Esc"]]:
				txt(x+15,base+23,line[0],23,WHITE)
				txt(x+799,base+23,line[1],22,AQUA,2)
				base += 49
			for s in ["Gold arrows show when to jump or duck. Dodge red crosses.","Follow the crystals for a clear path. Six pickups raise your multiplier.","Cycle through Shield, Magnet, Sprint, Time warp and Spirit dash.","Dash passes solid traps. Jump over gaps or activate Shield."]:
				txt(x+15,base+33,s,20,DIM,0,regular)
				base += 40
			base += 35
		"graphics": step = 48
		"settings": step = 73
		_: step = 60
	menu(x,base,474 if side else 828,step)
	txt(x,top+778,("D-pad    Move       Cross    Select       Circle    Back" if dualsense else "D-pad    Move       A    Select       B    Back") if input_pad else "↑ ↓    Navigate       ← →    Adjust       Enter    Select       Esc    Back",17,DIM)

func hud() -> void:
	gradient(Vector2.ZERO,Vector2(w,205),Color("020b20de"),Color("020b2000"),true)
	gradient(Vector2(0,h-159),Vector2(w,159),Color("020b2000"),Color("020b20c9"),true)
	txt(55,87,"%06d"%r.score(),55,WHITE)
	txt(282,83,"%d m"%int(r.distance),29,GOLD)
	for i in 5:
		var x := 64.+i*37
		diamond(x,128,17,Color("081a35"))
		diamond(x,128,14,Color("ff736c") if i<r.health else LITE)
		if i<r.health:
			star(x,128,7,WHITE)
	if r.chain>0:
		txt(267,135,"×%d    COMBO"%r.multiplier(),19,AQUA)
	txt(center,57,("DAILY    /    " if daily else "")+Route.NAMES[zone].to_upper(),20,WHITE,1)
	rect(center-136,78,272,3,LITE)
	rect(center-136,78,272*fmod(r.distance,360.)/360.,3,GOLD)
	diamond(center-136+272*fmod(r.distance,360.)/360.,79,7,GOLD)
	diamond(w-294,66,21,AQUA)
	star(w-294,66,11,WHITE)
	txt(w-267,78,"%03d"%r.crystals,34,WHITE)
	draw_circle(Vector2(w-83,67),29,BG)
	draw_arc(Vector2(w-83,67),29,0,TAU,48,GOLD,1.3,true)
	for i in [-1,1]:
		rect(w-85+i*6,57,4,20,WHITE)
	var n := r.power
	var left := r.cooldown[n]
	var status := ("%.1f s"%r.times[n] if r.times[n]>0 else ("%.1f s"%left if left>0 else ("Ready" if r.energy>=Runner.COST[n] else "Charging")))
	rect(50,h-137,375,103,BG)
	rect(50,h-137,3,103,AQUA)
	star(91,h-88,23,AQUA if r.times[n]>0 or left<=0 else DIM)
	draw_arc(Vector2(91,h-88),30,-PI*.5,TAU*(1-left/Runner.COOLDOWN[n])-PI*.5,48,GOLD,2.3,true)
	txt(142,h-96,Runner.POWERS[n],25,WHITE)
	txt(407,h-96,status,19,AQUA,2)
	rect(143,h-76,261,6,LITE)
	rect(143,h-76,261*r.energy/100.,6,AQUA)
	txt(142,h-46,"%d energy    /    %d cost"%[roundi(r.energy),Runner.COST[n]],16,DIM)
	txt(w-54,h-60,prompt("cycle")+"    Cycle       "+prompt("ability")+"    Activate",20,WHITE,2)
	if r.distance<64:
		txt(center,h-69,prompt("left")+"  /  "+prompt("right")+"   Move       "+prompt("jump")+"   Jump       "+prompt("slide")+"   Slide",19,WHITE,1)
	if r.grace>1.08:
		rect(0,0,w,h,Color(1.,.04,.08,(r.grace-1.08)*.78))

