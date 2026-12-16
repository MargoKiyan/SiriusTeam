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
			if index > 2 and OS.get_environment("GALLERY").get_file() != "campaign": break
			root.get_node("Global").reset_level_data()
			game.load_level(path)
			var room = game.level_holder.get_child(0)
			if room.has_method("finish_intro"): room.finish_intro()
			for i in 65: await physics_frame
			await RenderingServer.frame_post_draw
			var art := room.get_node("Environment16") as Node2D
			var counts: Array[int] = []
			for layer in art.get_children():
				if layer is TileMapLayer:
					assert(layer.tile_set.tile_size == Vector2i(16,16))
					assert(layer.tile_set.get_source(0).texture_region_size == Vector2i(16,16))
					assert(not layer.collision_enabled and layer.scale == Vector2.ONE)
					counts.append(layer.get_used_cells().size())
			print(path," cells ",counts)
			if index <= 2: assert(counts == ([810,544] if index == 1 else [2176]))
			var img := root.get_texture().get_image()
			var file := "%02d-%s.png" % [index,path.get_file().get_basename()]
			if img.save_png(OS.get_environment("GALLERY").path_join(file)) != OK:
				quit(1)
				return
			if index <= 2:
				var actor = room.get_node("Player")
				var samples := [Vector2(534,504),Vector2(909,504)] if index==1 else [Vector2(72,151),Vector2(687,134)]
				for point in samples:
					actor.reset_at(point)
					actor.get_node("Camera2D").reset_smoothing()
					for i in 55: await physics_frame
					await RenderingServer.frame_post_draw
					img = root.get_texture().get_image()
					if img.save_png(OS.get_environment("GALLERY").path_join("detail-%02d-%d.png"%[index,point.x])) != OK:
						quit(1)
						return
			print(file, " nodes ", get_node_count(), " static ", OS.get_static_memory_usage())
	game.show_menu()
	await root.get_node("Global").audio.shutdown()
	quit()
