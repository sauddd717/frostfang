class_name Benchmark
extends Node

# Optional fixed route. Measure actual CPU wall time between rendered frames.
# Shader / segment warmup is excluded at the beginning of each 8-second sample.
var game: Node
var frame_times: Array[float] = []
var t0: int
var last: int
var sector := -1

func run(root: Node) -> void:
	game = root
	game.key = 81031
	game.start(false,true)
	game.hud.overlay = true
	print("Local benchmark | ",RenderingServer.get_video_adapter_name()," | ",get_viewport().get_texture().get_image().get_size()," | ",Options.PRESETS[Profile.settings.preset])
	print("Cap ",Engine.max_fps,", VSync ",DisplayServer.window_get_vsync_mode())
	stage()

func stage() -> void:
	sector += 1
	if sector==4:
		set_process(false)
		print("BENCHMARK COMPLETE")
		game.shutdown()
		return
	game.runner.distance = sector*Route.ZONE*Route.LENGTH
	game.world.reset(game.runner,game.key)
	game.world.update(game.runner,"play",.0,true)
	frame_times.clear()
	t0 = Time.get_ticks_usec()
	last = t0

func _process(_delta: float) -> void:
	if not game:
		return
	var r: Runner = game.runner
	var target := Route.safe(floori((r.distance+3.)/30.),game.key)
	if target!=r.lane:
		r.command("right" if target>r.lane else "left")
	var t := Time.get_ticks_usec()
	if last>=t0+1500000:
		frame_times.append((t-last)*.001)
	last = t
	if t>=t0+9500000 and frame_times.size()>1:
		frame_times.sort()
		var n := frame_times.size()
		var total := 0.
		for ms in frame_times:
			total += ms
		print("%s | %d frames | %.2f FPS | median %.2f ms | p95 %.2f ms | p99 %.2f ms"%[Route.NAMES[sector],n,1000.*n/total,frame_times[n/2],frame_times[int(.95*n)],frame_times[int(.99*n)]])
		stage()
