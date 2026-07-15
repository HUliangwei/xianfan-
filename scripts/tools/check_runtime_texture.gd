extends SceneTree

func _initialize():
	var p = "res://assets/models2d/characters/extracted/steward-xu/prop.png"
	var g = ProjectSettings.globalize_path(p)
	print("exists_res=", ResourceLoader.exists(p))
	print("global=", g)
	print("exists_file=", FileAccess.file_exists(g))
	var img = Image.new()
	print("load=", img.load(g), " size=", img.get_size())
	quit(0)
