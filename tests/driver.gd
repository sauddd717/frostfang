extends Node

var game: Node
var errors := 0
var checks := 0
var save_name := "user://frostfang-qa-"+str(Time.get_ticks_usec())+".json"

func begin(root: Node) -> void:
	game = root
	if "--qa" in OS.get_cmdline_user_args():
		await suite()
	elif "--capture" in OS.get_cmdline_user_args() or "--film" in OS.get_cmdline_user_args():
		var capture: Node = load("res://tests/capture.gd").new()
		add_child(capture)
		capture.call_deferred("begin",root)

func check(value: bool,label: String) -> void:
	checks += 1
	if not value:
		push_error("FAILED "+label)
		errors += 1

func press(key: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = key
	e.pressed = true
	game._input(e)

func pad(button: JoyButton) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = button
	e.pressed = true
	game._input(e)

func suite() -> void:
	game.set_process(false)
	print("QA start ",Engine.get_version_info().string)
	check(game.mode=="home" and game.world.pool.size()==8,"loaded title")
	check(game.world.tiger.rig.get_bone_count()==25,"skeletal hierarchy")
	check(game.world.tiger.anim.get_animation_list().size()==12,"authored animation set")
	press(KEY_DOWN)
	check(game.hud.selected==1,"keyboard selection")
	pad(JOY_BUTTON_DPAD_UP)
	pad(JOY_BUTTON_A)
	check(game.mode=="play","pad navigation")
	press(KEY_A)
	game._process(.11)
	game._process(.11)
	check(is_equal_approx(game.runner.lateral,-2.6),"lane transition")
	var axis := InputEventJoypadMotion.new()
	axis.axis = JOY_AXIS_LEFT_X
	axis.axis_value = .09
	game._input(axis)
	check(game.runner.lane==-1,"dead zone")
	axis.axis_value = .85
	game._input(axis)
	game._input(axis)
	check(game.runner.lane==0,"one lane per analog deflection")
	pad(JOY_BUTTON_A)
	game._process(.1)
	check(game.runner.height>.6,"pad jump")
	for i in 10:
		game._process(.1)
	check(game.runner.height==0,"land after jump")
	press(KEY_S)
	check(game.runner.slide>0,"slide")
	press(KEY_ESCAPE)
	var d: float = game.runner.distance
	game._process(.1)
	check(game.mode=="pause" and game.runner.distance==d,"pause freezes simulation")
	press(KEY_ESCAPE)
	game._process(.1)
	check(game.runner.distance>d,"resume")
	press(KEY_Q)
	press(KEY_SHIFT)
	check(game.runner.times[1]>0,"magnet activation")
	for i in 12:
		game._process(.1)
	check(game.runner.crystals>0 and game.runner.score()>4*game.runner.distance,"pickup score")
	game.runner.health = 1
	game.runner.collide(1)
	game._process(.1)
	check(game.mode=="over" and Profile.stats.runs==1,"game over and progression")
	press(KEY_R)
	check(game.mode=="play" and game.runner.health==5 and game.runner.distance==0.,"restart")
	game.pause()
	game.enter("settings")
	game.enter("remap")
	press(KEY_ENTER)
	press(KEY_J)
	press(KEY_DOWN)
	pad(JOY_BUTTON_A)
	pad(JOY_BUTTON_Y)
	check(Profile.keys.left==KEY_J and Profile.pad.right==JOY_BUTTON_Y,"rebind keyboard and pad")
	game.hud.selected = 6
	press(KEY_ENTER)
	check(Profile.keys==Profile.DEFAULT_KEYS and Profile.pad==Profile.DEFAULT_PAD,"reset mappings")
	game.title()
	game.enter("settings")
	game.enter("graphics")
	for i in 4:
		game.select_item(1)
		check(game.world.env.ssao_enabled==bool(Profile.settings.ao) and game.world.sun.shadow_enabled==(Profile.settings.shadows>0),"preset "+str(i))
		check(is_equal_approx(get_viewport().scaling_3d_scale,Options.SCALES[Profile.settings.scale]),"scale "+str(i))
	if DisplayServer.get_name()!="headless":
		for i in [1,2,0]:
			Profile.settings.resolution = i
			Options.display(get_window())
			for j in 8:
				await get_tree().process_frame
			print("Window ",get_window().size)
			var usable := DisplayServer.screen_get_usable_rect(get_window().current_screen).size
			check(get_window().size==Options.SIZES[i].min(Vector2i(usable.x,maxi(540,usable.y-32))),"window "+str(i))
	mechanics()
	save_test()
	fairness()
	await endurance()
	print("QA RESULT ",checks," checks / ",errors," failures")
	Sound.silence()
	await get_tree().create_timer(.42).timeout
	get_tree().quit(1 if errors>0 else 0)

func mechanics() -> void:
	for i in 10:
		var r := Runner.new()
		r.collide(i)
		r.collide(i)
		check(r.health==4,"damage cooldown "+str(i))
		r.grace = 0
		r.height = 1 if i in Route.LEAP else 0
		r.slide = .5 if i in Route.DUCK else 0.
		r.collide(i)
		check(r.health==(4 if i in Route.LEAP or i in Route.DUCK else 3),"response "+str(i))
	for i in 5:
		var r := Runner.new()
		r.power = i
		r.command("ability")
		var cost := r.energy
		r.command("ability")
		check(r.times[i]>0 and cost==75-Runner.COST[i] and cost==r.energy,"power and cooldown "+str(i))
		r.tick(.02)
		if i==0 or i==4:
			r.collide(1)
			check(r.health==5,"protection")
			r.collide(3)
			check(r.health==(5 if i==0 else 4),"gap protection")
		if i==2 or i==3:
			check(r.speed>13 if i==2 else r.speed<7,"speed effect")
		for j in 1000:
			r.tick(.016)
		check(r.cooldown[i]==0 and r.times[i]==0,"power expired")
		r.energy = 0
		r.command("ability")
		check(r.times[i]==0,"insufficient energy")
	var c := Runner.new()
	for i in 40:
		c.collect()
	check(c.multiplier()==5,"combo limit")
	c.tick(5.)
	check(c.multiplier()==1,"combo timeout")

func save_test() -> void:
	Profile.path = save_name
	Profile.temporary = false
	Profile.settings.music = 3
	Profile.stats.best = 1234
	check(Profile.save(),"first save")
	Profile.stats.best = 7654
	check(Profile.save(),"atomic replace")
	Profile.settings.music = 8
	check(Profile.read_disk() and Profile.stats.best==7654 and Profile.settings.music==3,"reload settings and best")
	var broken := FileAccess.open(save_name,FileAccess.WRITE)
	if broken:
		broken.store_string("{truncated")
		broken.close()
	check(Profile.read_disk() and Profile.stats.best==1234,"backup recovery")
	check(Profile.save(),"rewrite recovered file")
	Profile.temporary = true
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(save_name+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(save_name+suffix))

func fairness() -> void:
	var seen: Dictionary = {}
	var failed := 0
	for seed_key in 128:
		var prev := 0
		for i in 512:
			var safe := Route.safe(i,seed_key)
			var row := Route.pattern(i,seed_key)
			var used: Array[int] = []
			if abs(safe-prev)>1 or row!=Route.pattern(i,seed_key):
				failed += 1
			for trap in row:
				seen[trap.y] = true
				if trap.x==safe or trap.x in used or abs(trap.x)>1:
					failed += 1
				used.append(trap.x)
			prev = safe
	check(failed==0 and seen.size()==10,"65536 rows, repeatability, adjacency, 10 types")
	check(Route.WIDTH/12.8 < 30./(21.*1.32),"lane transition at maximum sprint")
	print("Generator rows 65536, failed invariants ",failed)

func endurance() -> void:
	game.key = 81031
	game.start(false,true)
	var r: Runner = game.runner
	var initial := 0.
	var nodes := 0.
	var peak := 0.
	for i in 6000:
		var row := floori((r.distance+3.)/30.)
		var target := Route.safe(row,game.key)
		if r.lane!=target:
			r.command("left" if r.lane>target else "right")
		if i%130==0:
			r.power = 2
			r.command("ability")
		game._process(.1)
		if i%75==0:
			await get_tree().process_frame
			var mem := Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.
			if i==1500:
				initial = mem
				nodes = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			peak = maxf(peak,mem)
	var last := Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.
	var end_nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	print("600 simulated seconds, distance ",int(r.distance),"m, pickups ",r.crystals,", health ",r.health)
	print("Static MiB warm / sampled peak / final ",initial," / ",peak," / ",last,". Nodes warm / final ",nodes," / ",end_nodes)
	check(r.health==5 and r.distance>11000 and r.crystals>2000,"ten minute continuous run")
	check(game.world.pool.size()==8 and end_nodes<nodes+160,"bounded sector and node counts")
	check(last<initial+32.,"static memory growth under 32 MiB")
