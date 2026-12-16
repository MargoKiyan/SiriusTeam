extends SceneTree

var game: Node
var global: Node
var shots := OS.get_environment("PROSTHESIS_SHOT_DIR")

func _initialize() -> void:
	call_deferred("verify")

func key_escape() -> void:
	var key := InputEventKey.new()
	key.keycode = KEY_ESCAPE
	key.pressed = true
	Input.parse_input_event(key)
	await process_frame
	key = InputEventKey.new()
	key.keycode = KEY_ESCAPE
	Input.parse_input_event(key)
	await process_frame

func shot(file: String) -> void:
	await process_frame
	await process_frame
	if not shots.is_empty() and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(shots.path_join("menu-" + file + ".png")) == OK)

func verify() -> void:
	global = root.get_node("Global")
	game = load("res://main_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		root.size = Vector2i(1152, 720)
	await process_frame
	var menu = game.get_node("UILayer/MainMenu")
	assert(menu.visible and not menu.options.visible)
	await shot("main")
	menu._open_credits()
	await process_frame
	assert(menu.credits.visible and not menu.content.visible)
	await key_escape()
	assert(not menu.credits.visible and menu.content.visible)
	menu._on_levsel_pressed()
	assert(menu.levels.visible)
	assert(menu.levels.find_children("*", "Button", true, false).size() == 6)
	await shot("levels")
	await key_escape()
	assert(not menu.levels.visible)
	menu._on_options_pressed()
	assert(menu.options.visible)
	menu.options._apply_volume(0.0)
	assert(is_zero_approx(AudioServer.get_bus_volume_linear(0)))
	menu.options._refresh()
	await shot("audio")
	for channel in global.audio.MIX:
		var bus := AudioServer.get_bus_index(channel)
		var gain := AudioServer.get_bus_volume_linear(bus)
		menu.options._mix(0.25, channel)
		var cfg := ConfigFile.new()
		assert(cfg.load("user://menu_settings.cfg") == OK and is_equal_approx(cfg.get_value("sound", channel), 0.25))
		assert(is_equal_approx(AudioServer.get_bus_volume_linear(bus), 0.25))
		menu.options._mix(gain, channel)
	menu.options._show_category(1)
	await shot("controls")
	var left: Button = menu.options.bindings[0]
	left.listening = true
	var collision := InputEventKey.new()
	collision.keycode = KEY_D
	collision.physical_keycode = KEY_D
	collision.pressed = true
	left._input(collision)
	assert(left.text == "In use" and InputMap.action_get_events("move_left")[0].physical_keycode == KEY_A)
	menu.options._show_category(2)
	menu.options._toggle_fullscreen()
	var saved := ConfigFile.new()
	assert(saved.load("user://menu_settings.cfg") == OK and saved.has_section_key("display", "fullscreen"))
	menu.options._toggle_fullscreen()
	await shot("display")
	await key_escape()
	assert(not menu.options.visible and menu.content.visible)
	game.start_practice(2)
	await process_frame
	assert(game.practice_run and game.current_level_path.ends_with("area_3.tscn"))
	for room in game.CAMPAIGN.CHAPTERS[1]:
		game.next_level()
	assert(menu.visible and not game.practice_run)
	game.start_new_game()
	await process_frame
	await key_escape()
	assert(global.is_paused)
	var pause = game.get_node("UILayer/Pause")
	await shot("pause")
	pause._on_options_button_pressed()
	assert(pause.options.visible)
	pause.options._show_category(1)
	var key_button = pause.options.bindings[0]
	key_button.listening = true
	await key_escape()
	assert(not key_button.listening and pause.options.visible and global.is_paused)
	await key_escape()
	assert(global.is_paused and not pause.options.visible)
	await key_escape()
	assert(not global.is_paused)
	for chapter in game.CAMPAIGN.CHAPTERS:
		for room in chapter:
			game.next_level()
	await process_frame
	assert(game.get_node_or_null("UILayer/EndScreen") != null)
	await shot("end")
	game.show_menu()
	await process_frame
	if DisplayServer.get_name() != "headless":
		root.size = Vector2i(800, 600)
	menu._on_options_pressed()
	menu.options._show_category(1)
	await shot("small-controls")
	print("PASS: main menu, level select, all settings tabs, Escape navigation, pause/resume and completion.")
	if not shots.is_empty() and DisplayServer.get_name() != "headless":
		print("PASS: menu screenshots captured, including the controls at 800x600.")
	if DisplayServer.get_name() != "headless":
		await root.get_node("Global").audio.shutdown()
	quit()
