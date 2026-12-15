extends Node

# Editor-only director. All frames use the game's own viewport and inputs.
var game: Node
var filming := false
var pilot := false
var losing := false
var next_jump := 0.
var frames: Array[float] = []
var stamp := 0
var no_sample := 0
var directory := "res://media/screens/"

func begin(root: Node) -> void:
	game = root
	filming = "--film" in OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	if filming:
		await movie()
	else:
		get_window().mode = Window.MODE_FULLSCREEN
		await album()
	game.shutdown()

func _process(_dt: float) -> void:
	if not pilot:
		return
	var r: Runner = game.runner
	var row := floori((r.distance+3.)/30.)
	var target := Route.safe(row,game.key)
	if losing:
		var hazards := Route.pattern(row,game.key)
		if not hazards.is_empty():
			target = hazards[0].x
	if target!=r.lane:
		r.command("right" if target>r.lane else "left")
	if next_jump>0 and r.distance>next_jump:
		r.command("jump")
		next_jump = 0.
	if not filming:
		var now := Time.get_ticks_usec()
		if stamp and no_sample==0 and r.distance>52 and r.distance<1400:
			frames.append((now-stamp)*.001)
		stamp = now
		no_sample = maxi(0,no_sample-1)

func wait_frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := get_viewport().get_texture().get_image()
	var result := frame.save_jpg(ProjectSettings.globalize_path(directory+label+".jpg"),.96)
	no_sample = 6
	print("Frame ",label," ",frame.get_size()," at ",game.runner.distance," : ",error_string(result))

func begin_run() -> void:
	game.key = 81031
	game.start(false,true)
	pilot = true

func until(meters: float) -> void:
	while game.runner.distance<meters and game.mode=="play":
		await get_tree().process_frame

func power(i: int) -> void:
	while game.runner.power!=i:
		game.runner.command("cycle")
	game.runner.command("ability")

func album() -> void:
	await wait_frames(85)
	await shot("01-title")
	game.change("portrait")
	await wait_frames(94)
	await shot("02-frostfang")
	game.change("graphics")
	await wait_frames(48)
	await shot("03-graphics")
	begin_run()
	await until(5.)
	await shot("04-jungle")
	await until(35.)
	await shot("05-guardians")
	await until(59.)
	power(0)
	await until(91.)
	await shot("06-shield")
	await until(134.)
	game.runner.command("jump")
	await until(138.)
	await shot("07-leap")
	await until(165.)
	game.hud.overlay = true
	await until(191.)
	await shot("08-live-performance")
	game.hud.overlay = false
	await until(244.)
	power(1)
	await until(286.)
	await shot("09-magnet")
	await until(387.)
	await shot("10-temple")
	await until(435.)
	await shot("11-sanctum")
	await until(534.)
	power(2)
	await until(598.)
	await shot("12-sprint")
	await until(746.)
	await shot("13-kingdom")
	await until(831.)
	await shot("14-islands")
	await until(966.)
	power(3)
	await until(993.)
	await shot("15-time")
	await until(1096.)
	await shot("16-cavern")
	await until(1169.)
	await shot("17-cascade")
	await until(1290.)
	power(4)
	await until(1485.)
	game.pause()
	await wait_frames(50)
	await shot("18-pause")
	game.back()
	losing = true
	while game.mode=="play" and game.runner.distance<2200.:
		await get_tree().process_frame
	pilot = false
	await wait_frames(135)
	await shot("19-final")
	if frames.size()>20:
		frames.sort()
		print("Sampled intervals ",frames.size()," mean FPS ",1000./(frames.reduce(func(acc: float,x: float)->float:return acc+x,0.)/frames.size())," p50 ms ",frames[frames.size()/2]," p95 ms ",frames[int(.95*frames.size())]," p99 ms ",frames[int(.99*frames.size())])

func movie() -> void:
	await wait_frames(84)
	game.change("portrait")
	await wait_frames(67)
	begin_run()
	next_jump = 34.
	await until(57.)
	power(0)
	await until(100.)
	# Cut to subsequent stages of the same route, retaining the scripted controls.
	for sector in [12,24,36]:
		game.runner.distance = sector*Route.LENGTH
		game.world.reset(game.runner,game.key)
		game.world.update(game.runner,"play",0.,true)
		next_jump = game.runner.distance+44.
		await wait_frames(24)
		power(1 if sector==12 else (2 if sector==24 else 3))
		await wait_frames(181)
	pilot = false
	game.title()
	await wait_frames(92)
