extends Node

var samples: Dictionary = {}
var tracks: Array[AudioStreamPlayer] = []
var pool: Array[AudioStreamPlayer] = []
var water: AudioStreamPlayer3D
var cursor := 0

func _ready() -> void:
	for key in ["music","jungle","water","menu","jump","land","foot","hit","gem","end","guard","deny","unlock","power0","power1","power2","power3","power4"]:
		var clip := load("res://assets/audio/"+key+".wav") as AudioStreamWAV
		if key in ["music","jungle","water"]:
			clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
			clip.loop_end = int(clip.get_length()*clip.mix_rate)
		samples[key] = clip
	for key in ["music","jungle"]:
		var player := AudioStreamPlayer.new()
		add_child(player)
		player.stream = samples[key]
		tracks.append(player)
	water = AudioStreamPlayer3D.new()
	water.stream = samples.water
	water.unit_size = 7
	water.max_distance = 65
	add_child(water)
	for i in 14:
		var player := AudioStreamPlayer.new()
		add_child(player)
		pool.append(player)
	apply()
	if DisplayServer.get_name()!="headless":
		for track in tracks:
			track.play()
		water.play()

func apply() -> void:
	var a := Profile.settings
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.00001,a.master*.1)))
	tracks[0].volume_db = linear_to_db(maxf(.00001,a.music*.12))
	tracks[1].volume_db = linear_to_db(maxf(.00001,a.ambience*.105))
	water.volume_db = tracks[1].volume_db-5

func play(key: String, pitch: float=1.0) -> void:
	if not samples.has(key) or DisplayServer.get_name()=="headless":
		return
	var n := pool[cursor]
	cursor = (cursor+1)%pool.size()
	n.stream = samples[key]
	n.pitch_scale = pitch
	n.volume_db = linear_to_db(maxf(.00001,Profile.settings.effects*.076)) - (8 if key=="foot" else 2)
	n.play()

func silence() -> void:
	for player in tracks+pool:
		player.stop()
		player.stream = null
	water.stop()
	water.stream = null
	samples.clear()

func _exit_tree() -> void:
	silence()
