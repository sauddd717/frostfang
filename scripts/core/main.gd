extends Node3D

signal loaded
var world := Temple.new()
var runner := Runner.new()
var hud := Interface.new()
var mode := "load"
var history: Array = []
var key := 216
var daily := false
var footsteps := 0.
var axis_x := 0
var axis_y := 0
var last_zone := 0
var device := 0
var closing := false
var automated := false

func _ready() -> void:
	automated = Profile.temporary
	get_tree().auto_accept_quit = false
	get_window().min_size = Vector2i(960,540)
	if not automated:
		Options.display(get_window())
	var layer := CanvasLayer.new()
	add_child(layer)
	hud.r = runner
	layer.add_child(hud)
	Profile.unlocked.connect(on_unlock)
	await get_tree().process_frame
	add_child(world)
	world.setup()
	for i in Temple.POOL:
		world.next_sector(key)
		hud.progress = (i+1.)/Temple.POOL
		await get_tree().process_frame
	title()
	loaded.emit()
	if "--benchmark" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless":
		var bench := Benchmark.new()
		add_child(bench)
		get_window().mode = Window.MODE_FULLSCREEN
		for i in 16:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		bench.run(self)
		return
	if "--smoke-test" in OS.get_cmdline_user_args():
		await smoke()
		return
	if OS.has_feature("editor") and automated and FileAccess.file_exists("res://tests/driver.gd"):
		var test: Node = load("res://tests/driver.gd").new()
		add_child(test)
		test.call_deferred("begin",self)

func _notification(what: int) -> void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		shutdown()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="play" and not automated:
		pause()

func shutdown() -> void:
	if closing:
		return
	closing = true
	Profile.save()
	Sound.silence()
	await get_tree().create_timer(.38).timeout
	get_tree().quit()

func title() -> void:
	history.clear()
	runner = Runner.new()
	hud.r = runner
	hud.new_best = false
	hud.popups.clear()
	hud.ttl = 0
	world.reset(runner,216)
	for sector in world.pool:
		for g in sector.gems:
			g.visible = false
	change("home")
	world.update(runner,mode,0.,true)

func start(is_daily: bool=false,retry: bool=false) -> void:
	history.clear()
	daily = is_daily
	if not retry:
		key = int(Time.get_date_string_from_system().replace("-","")) if daily else randi_range(10,9999999)
	runner = Runner.new()
	runner.event.connect(on_event)
	hud.r = runner
	hud.daily = daily
	hud.ttl = 0.
	hud.popups.clear()
	hud.new_best = false
	last_zone = 0
	footsteps = .27
	world.reset(runner,key)
	change("play")
	world.update(runner,mode,0.,true)
	Sound.play("unlock",.78)

func change(next: String,idx: int=0) -> void:
	mode = next
	hud.show_page(next,idx)
	var paused: bool = mode=="pause" or (not history.is_empty() and history[0][0]=="pause")
	world.process_mode = Node.PROCESS_MODE_DISABLED if paused else Node.PROCESS_MODE_INHERIT
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if mode=="play" else Input.MOUSE_MODE_VISIBLE

func pause() -> void:
	history.clear()
	change("pause")

func enter(page: String) -> void:
	history.append([mode,hud.selected])
	change(page)

func back() -> void:
	hud.mapping = ""
	if history.is_empty():
		if mode=="pause":
			change("play")
		elif mode=="over":
			title()
		elif mode=="home":
			hud.selected = Interface.MENUS.home.size()-1
		return
	var prev: Array = history.pop_back()
	change(prev[0],prev[1])
	Profile.save()

func select_item(direction: int=0) -> void:
	var idx := hud.selected
	var fields: Array = Interface.FIELDS.get(mode,[])
	var item: String = Interface.MENUS[mode][idx]
	Sound.play("menu",1.08)
	if idx<fields.size():
		var field: String = fields[idx]
		if mode=="remap":
			hud.mapping = field
			return
		var a := Profile.settings
		var max_val: int = Profile.MAXVAL[field]
		if field=="skin":
			max_val = mini(2,Profile.level()-1)
		if field=="resolution" and a.display!=0:
			return
		if field=="fsr" and a.scale>=3:
			a.scale = 2
			a.fsr = 0
		a[field] = posmod(a[field]+(direction if direction!=0 else 1),max_val+1)
		if field=="preset":
			Options.preset()
		if field=="scale" and a.scale>=3:
			a.fsr = 0
		if field in ["display","resolution","vsync"]:
			Options.display(get_window())
		world.apply()
		Profile.save()
		return
	if direction!=0:
		return
	match item:
		"Start run": start()
		"Daily challenge": start(true)
		"Restart","Run again": start(daily,true)
		"Resume": change("play")
		"Return to title": title()
		"Journal": enter("stats")
		"Achievements": enter("badges")
		"Settings": enter("settings")
		"How to play": enter("help")
		"Credits": enter("credits")
		"Display": enter("display")
		"Graphics": enter("graphics")
		"Audio": enter("audio")
		"Controls & camera": enter("controls")
		"Remap buttons": enter("remap")
		"Reset defaults":
			Profile.keys = Profile.DEFAULT_KEYS.duplicate()
			Profile.pad = Profile.DEFAULT_PAD.duplicate()
			Profile.save()
		"Back": back()
		"Exit game": shutdown()

func on_unlock(badge: String) -> void:
	hud.popups.append("Achievement   •   "+badge)
	Sound.play("unlock")

func on_event(kind: String) -> void:
	if kind=="gem":
		Profile.award(0)
	if kind in ["hit","end"]:
		world.camera.impact = .135
		vibrate(.55,.84,.24)
	if kind.begins_with("power"):
		vibrate(.12,.4,.14)
		hud.popups.append(Runner.POWERS[runner.power]+"   •   Active")
	if kind=="deny" and hud.popups.size()<2:
		hud.popups.append("Power recharging")
	if kind=="guard":
		Profile.award(6)
	Sound.play(kind,1.+runner.chain%6*.06 if kind=="gem" else 1.)

func vibrate(weak: float,strong: float,duration: float) -> void:
	if Profile.settings.vibration and device in Input.get_connected_joypads():
		Input.start_joy_vibration(device,weak,strong,duration)

func finish() -> void:
	hud.new_best = runner.score()>Profile.stats.best
	Profile.finish(runner,daily,key)
	change("over")

func _process(delta: float) -> void:
	if closing or mode=="load" or mode=="pause" or (not history.is_empty() and history[0][0]=="pause"):
		return
	var dt := minf(delta,.12)
	if mode=="play":
		# Bound each collision step to < 0.25 m even during an accelerated sprint.
		var ticks := maxi(1,ceili(dt*120.))
		for j in ticks:
			runner.tick(dt/ticks)
			world.adjust(runner)
			for sector in world.pool:
				if absf(sector.start+15.-runner.distance)<23:
					sector.update(runner,world.time,true)
			if runner.health==0:
				finish()
				break
		footsteps -= dt
		if footsteps<=0 and runner.height==0 and runner.slide<=0:
			footsteps = 2.42/runner.speed
			Sound.play("foot",randf_range(.83,1.1))
		var zone := floori(runner.distance/360.)
		if zone!=last_zone:
			last_zone = zone
			if zone<=4:
				Profile.award(zone+1)
	world.update(runner,mode,dt)

func bind(target: Dictionary,code: int) -> void:
	var f := hud.mapping
	for k in target:
		if target[k]==code:
			target[k] = target[f]
			break
	target[f] = code
	hud.mapping = ""
	Profile.save()
	Sound.play("menu")

func _input(e: InputEvent) -> void:
	if automated and "--qa" not in OS.get_cmdline_user_args():
		return
	if mode=="load" or closing:
		return
	if e is InputEventMouse:
		if mode=="play":
			if e is InputEventMouseButton and e.pressed and e.position.distance_to(Vector2(hud.w-83,67))<=40:
				pause()
			return
		if hud.mapping!="":
			return
		for i in hud.hitboxes.size():
			if hud.hitboxes[i].has_point(e.position):
				hud.selected = i
				if e is InputEventMouseButton and e.pressed:
					select_item(-1 if e.button_index==MOUSE_BUTTON_RIGHT else 0)
				return
		return
	var code := -1
	var joy := -1
	var action := ""
	if e is InputEventKey and e.pressed and not e.echo:
		hud.input_pad = false
		code = e.keycode
		if code==KEY_F11:
			Profile.settings.display = 1 if Profile.settings.display==0 else 0
			Options.display(get_window())
			Profile.save()
			return
		if code==KEY_F3:
			hud.overlay = not hud.overlay
			return
		if hud.mapping!="":
			if code==KEY_ESCAPE:
				hud.mapping = ""
			elif code not in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_ENTER]:
				bind(Profile.keys,code)
			return
	elif e is InputEventJoypadButton or e is InputEventJoypadMotion:
		device = e.device
		hud.dualsense = "Dual" in Input.get_joy_name(device) or "PS5" in Input.get_joy_name(device) or "PlayStation" in Input.get_joy_name(device)
		if e is InputEventJoypadMotion:
			if hud.mapping!="":
				return
			var axis: int = signi(roundi(e.axis_value*100)) if absf(e.axis_value)>.10+.05*Profile.settings.deadzone else 0
			if e.axis==JOY_AXIS_LEFT_X and axis!=axis_x:
				axis_x = axis
				if axis!=0:
					action = "left" if axis<0 else "right"
			elif e.axis==JOY_AXIS_LEFT_Y and axis!=axis_y:
				axis_y = axis
				if axis!=0:
					action = "up" if axis<0 else "down"
			if action=="":
				return
		elif e.pressed:
			joy = e.button_index
			if hud.mapping!="":
				if joy==JOY_BUTTON_START:
					hud.mapping = ""
				else:
					bind(Profile.pad,joy)
				return
		else:
			return
		hud.input_pad = true
	else:
		return
	if mode=="play":
		if code==KEY_ESCAPE or joy==JOY_BUTTON_START:
			pause()
			return
		if action=="down":
			action = "slide"
		if code in [KEY_LEFT,KEY_RIGHT,KEY_DOWN]:
			action = {KEY_LEFT:"left",KEY_RIGHT:"right",KEY_DOWN:"slide"}[code]
		for k in Profile.keys:
			if Profile.keys[k]==code or Profile.pad[k]==joy:
				action = k
		runner.command(action)
		return
	if mode=="over" and code==KEY_R:
		start(daily,true)
	elif code==KEY_ESCAPE or joy in [JOY_BUTTON_B,JOY_BUTTON_START]:
		back()
	elif code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or joy==JOY_BUTTON_A:
		select_item()
	elif code in [KEY_UP,KEY_W,KEY_DOWN,KEY_S] or joy in [11,12] or action in ["up","down"]:
		var inc := -1 if code in [KEY_UP,KEY_W] or joy==11 or action=="up" else 1
		hud.selected = posmod(hud.selected+inc,Interface.MENUS[mode].size())
		Sound.play("menu",.93)
	elif code in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D] or joy in [13,14] or action in ["left","right"]:
		select_item(-1 if code in [KEY_LEFT,KEY_A] or joy==13 or action=="left" else 1)

func smoke() -> void:
	# Runs the same menu and simulation as a player. No profile writes or test dependencies.
	print("SMOKE title ",mode," / sectors ",world.pool.size())
	start(true)
	await get_tree().create_timer(1.15).timeout
	runner.command("jump")
	await get_tree().create_timer(.27).timeout
	var jump_ok := runner.height>.4
	pause()
	var mark := runner.distance
	await get_tree().create_timer(.12).timeout
	var frozen := runner.distance==mark
	back()
	runner.command("ability")
	await get_tree().create_timer(.84).timeout
	if jump_ok and frozen and mode=="play" and runner.distance>mark and runner.times[0]>0 and runner.crystals>0:
		print("SMOKE PASS / ",runner.distance,"m / ",runner.crystals," crystals")
		shutdown()
	else:
		push_error("SMOKE FAILED")
		get_tree().quit(2)

