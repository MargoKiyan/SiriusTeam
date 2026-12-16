extends SceneTree
const FLOW = preload("res://scenes/game/campaign.gd")
func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://main_game.tscn").instantiate()
	root.get_node("SaveManager").save_path = "user://gallery-%d.json" % OS.get_process_id()
	root.add_child(game)
	current_scene = game
	root.mode = Window.MODE_WINDOWED
	for i in 15: await process_frame
	root.size = Vector2i(1152,648)
	game.start_practice(1)
	var index := 0
	for chapter in FLOW.CHAPTERS:
		for path in chapter:
			index += 1
			root.get_node("Global").reset_level_data()
			game.load_level(path)
			var room = game.level_holder.get_child(0)
			if room.has_method("finish_intro"): room.finish_intro()
			for i in 65: await physics_frame
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			img.resize(1152,roundi(1152.0 * img.get_height() / img.get_width()),Image.INTERPOLATE_LANCZOS)
			var file := "%02d-%s.png" % [index,path.get_file().get_basename()]
			if img.save_png(OS.get_environment("GALLERY").path_join(file)) != OK:
				quit(1)
				return
			print(file, " nodes ", get_node_count(), " static ", OS.get_static_memory_usage())
	game.show_menu()
	await root.get_node("Global").audio.shutdown()
	quit()
