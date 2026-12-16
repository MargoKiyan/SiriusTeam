extends SceneTree
var game: Node
var level: Node
var save_path := "user://office-visual-%d.json" % OS.get_process_id()
var shots := OS.get_environment("PROSTHESIS_SHOT_DIR")
func _initialize() -> void:
	call_deferred("run")
func shot(label: String) -> void:
	if level and not level.intro_active:
		var bg = level.background.get_node("BackgroundSprite")
		var rect: Rect2 = bg.get_global_transform_with_canvas() * bg.get_rect()
		if not rect.encloses(root.get_visible_rect()):
			push_error("Background exposes an edge at " + label + str(rect))
			quit(1)
			return
		print(label, " bg screen bounds ",rect, " viewport ",root.get_visible_rect(), " camera ",level.player.get_node("Camera2D").get_screen_center_position())
	await create_timer(0.35).timeout
	for i in 15: await process_frame
	if not shots.is_empty() and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(shots.path_join("office-" + label + ".png")) == OK)
func run() -> void:
	root.get_node("SaveManager").save_path = save_path
	game = load("res://main_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	root.mode = Window.MODE_WINDOWED
	for i in 12: await process_frame
	root.size = Vector2i(1152,648)
	game.start_new_game()
	await process_frame
	level = game.get_node("LevelHolder").get_child(0)
	await shot("intro")
	level.finish_intro()
	for i in 100: await process_frame
	await shot("start")
	var near_door: float = level.door.position.x - 42.0
	for x in [688, near_door, 688, 217]:
		if x == 688:
			level.tutorial_ui.say("A lightweight joint, a small actuator... Not a working leg. Not yet.", 2)
		if x == near_door:
			level.tutorial_ui.say("Start with a prototype.", 4)
		level.player.position = Vector2(x,504)
		level.player.velocity = Vector2.ZERO
		level.player.reset_physics_interpolation()
		level.player.get_node("Camera2D").reset_smoothing()
		for i in 50: await process_frame
		await shot(str(x))
	print("VISUAL PASS: intro and camera at start, middle, end, then back.")
	for suffix in ["", ".tmp", ".bak"]:
		if FileAccess.file_exists(save_path + suffix):
			DirAccess.remove_absolute(save_path + suffix)
	if DisplayServer.get_name() != "headless":
		await root.get_node("Global").audio.shutdown()
	quit()
