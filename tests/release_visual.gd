extends SceneTree

var shots := OS.get_environment("PROSTHESIS_SHOT_DIR")
var game: Node

func _initialize() -> void:
	call_deferred("run")

func capture(label: String) -> void:
	await RenderingServer.frame_post_draw
	if not shots.is_empty():
		var result := root.get_texture().get_image().save_png(shots.path_join(label + ".png"))
		if result != OK:
			push_error("Screenshot failed: " + label)
			quit(1)

func run() -> void:
	var saves := root.get_node("SaveManager")
	saves.save_path = "user://visual-%d.json" % OS.get_process_id()
	game = load("res://main_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	root.mode = Window.MODE_FULLSCREEN if OS.get_environment("PROSTHESIS_FULLSCREEN") == "1" else Window.MODE_WINDOWED
	for i in 10: await process_frame
	if root.mode == Window.MODE_WINDOWED:
		root.size = Vector2i(1280, 720)
	for i in 12: await process_frame
	await capture("title")
	game.main_menu._open_credits()
	for i in 5: await process_frame
	await capture("credits")
	game.start_practice(1)
	for i in 5: await process_frame
	game.level_holder.get_child(0).finish_intro()
	for i in 75: await physics_frame
	await capture("office")
	game.next_level()
	var room = game.level_holder.get_child(0)
	room._fit_prototype()
	for i in 27: await physics_frame
	await capture("fit")
	room.player.charge_dash(Vector2.RIGHT)
	for i in 5: await physics_frame
	await capture("dash")
	room._request_respawn(room.player,"Back to the entrance")
	for i in 4: await physics_frame
	await capture("return")
	game.load_level(game.CAMPAIGN.CHAPTERS[0][-1])
	for i in 12: await physics_frame
	var drone := get_first_node_in_group("route_drone") as Area2D
	room = game.level_holder.get_child(0)
	room.player.reset_at(drone.position + Vector2(-23, 4))
	for i in 6: await physics_frame
	await capture("warning")
	room.player.start_attack()
	for i in 7: await physics_frame
	await capture("strike")
	for chapter in [2, 3, 4, 5]:
		game.start_practice(chapter)
		for i in 20: await process_frame
		await capture("chapter-%d" % chapter)
		if chapter == 3:
			var samples := PackedFloat64Array()
			var last := Time.get_ticks_usec()
			for i in 180:
				await process_frame
				var now := Time.get_ticks_usec()
				samples.append((now - last) / 1000.0)
				last = now
			samples.sort()
			print("Windbreak 180 frames mode ", root.mode, " size ", root.size, " drawable ", root.get_texture().get_size(), " FPS ", Engine.get_frames_per_second(), " ms p50/p95 ", samples[90], "/", samples[171], " nodes ", get_node_count(), " memory ", OS.get_static_memory_usage(), " physics ms ", Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.0, " lights ", root.find_children("*","Light2D",true,false).size(), " CPU particles ", root.find_children("*","CPUParticles2D",true,false).size(), " GPU particles ", root.find_children("*","GPUParticles2D",true,false).size())
	game.load_level(game.END_SCREEN_PATH)
	root.get_node("Global").is_game_started = false
	for i in 8: await process_frame
	await capture("ending")
	game.show_menu()
	for i in 4: await process_frame
	game.queue_free()
	for i in 8: await process_frame
	if DisplayServer.get_name() != "headless":
		await root.get_node("Global").audio.shutdown()
	quit()
