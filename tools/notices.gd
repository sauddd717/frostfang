extends SceneTree
# Produce notices corresponding to the actual engine used by the build.
func _initialize() -> void:
	var f := FileAccess.open("res://docs/GODOT_NOTICES.txt", FileAccess.WRITE)
	f.store_line("Godot Engine "+Engine.get_version_info().string+"\n")
	f.store_line(Engine.get_license_text())
	for module in Engine.get_copyright_info():
		f.store_line("\n"+module.name)
		for part in module.parts:
			f.store_line("Files  "+", ".join(part.files))
			for notice in part.copyright:
				f.store_line("Copyright "+notice)
			f.store_line("License  "+part.license)
	var licenses := Engine.get_license_info()
	for key in licenses:
		f.store_line("\n"+key+"\n"+licenses[key])
	f.close()
	quit()
