extends SceneTree
var game: Node
var level: Node
var player: CharacterBody2D
var save: Node
var global: Node
var passed := 0
var slot := "user://office-regression-%d.json" % OS.get_process_id()
var future_slot := slot + ".future"

func _initialize() -> void:
	call_deferred("verify")

func frames(count: int) -> void:
	for i in count:
		await physics_frame
		await process_frame

func press(action: String) -> void:
	Input.action_press(action)
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	player._unhandled_input(event)

func release(action: String) -> void:
	Input.action_release(action)

func walk_to(x: float) -> void:
	var direction := signf(x - player.position.x)
	var action := "move_right" if direction > 0 else "move_left"
	press(action)
	for i in 2500:
		await frames(1)
		if (player.position.x - x) * direction >= 0: break
	release(action)
	await frames(12)
	assert(absf(player.position.x - x) < 8, "Could not walk to %s; position %s" % [x,player.position])

func use_interaction() -> void:
	await frames(3)
	var event := InputEventAction.new()
	event.action = "interact"
	event.pressed = true
	level._unhandled_input(event)
	await frames(40)

func check_layers() -> void:
	var env = level.get_node("Environment")
	var expected := {"BackgroundTileMap":150,"GroundTileMap":191,"DecorTileMap":4,"ForegroundTileMap":2}
	for name in expected:
		var layer: TileMapLayer = env.get_node(name)
		assert(layer.get_used_cells().size() == expected[name])
		for cell in layer.get_used_cells():
			var source := layer.tile_set.get_source(layer.get_cell_source_id(cell)) as TileSetAtlasSource
			var coords := layer.get_cell_atlas_coords(cell)
			assert(source.has_tile(coords))
			var image := source.texture.get_image()
			var region := source.get_tile_texture_region(coords)
			var opaque := 0
			for y in range(region.position.y, region.end.y):
				for x in range(region.position.x, region.end.x):
					if image.get_pixel(x,y).a > 0.1: opaque += 1
			assert(opaque > 0, "Empty atlas tile used at " + str(cell))
		if name != "GroundTileMap": assert(layer.tile_set.get_physics_layers_count() == 0)
	print("PASS tiles: verified counts, atlas coordinates, nonempty alpha and collision isolation")

func verify() -> void:
	global = root.get_node("Global")
	save = root.get_node("SaveManager")
	save.save_path = slot
	for suffix in ["", ".tmp", ".bak"]:
		if FileAccess.file_exists(slot + suffix): DirAccess.remove_absolute(slot + suffix)
	game = load("res://main_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.start_new_game()
	await frames(3)
	level = game.get_node("LevelHolder").get_child(0)
	player = level.player
	assert(level.intro_active and player.cinematic_locked)
	assert(not game.get_node("UILayer/HUD").visible)
	check_layers()
	level.finish_intro()
	await frames(30)
	assert(player.is_on_floor() and absf(player.position.y-504)<1)
	assert(player.story_limited)
	assert(player.z_index > level.door.z_index)
	var portal: Sprite2D = level.door.get_node("Visual")
	assert(portal.hframes == 4 and portal.texture.get_size() == Vector2(128,64))
	assert(portal.get_rect().size * portal.scale == Vector2(32,64))
	assert(is_equal_approx(portal.global_position.y,512.0))
	assert(level.door.get_node("CollisionShape2D").shape.size == Vector2(32,46))
	var bg: Sprite2D = level.get_node("BackgroundParallax/BackgroundSprite")
	assert((bg.get_global_transform_with_canvas() * bg.get_rect()).encloses(root.get_visible_rect()))
	var animation_player = player.get_node("PlayerAnimator/AnimationPlayer")
	assert(animation_player.has_animation("limp"))
	var limp: Animation = animation_player.get_animation("limp")
	var walk: Animation = animation_player.get_animation("move")
	for i in 6:
		assert(limp.track_get_key_value(0,i).region == walk.track_get_key_value(0,i).region)
		assert(is_equal_approx(limp.track_get_key_time(0,i), [0.0,0.24,0.36,0.48,0.60,0.80][i]))
	player.charge_dash(Vector2.RIGHT)
	player.start_attack()
	press("dash")
	release("dash")
	press("dash")
	press("attack_left")
	press("charge")
	press("run")
	await frames(10)
	for action in ["dash","attack_left","charge","run"]: release(action)
	assert(not player.is_dashing and not player.is_attacking and not player.wall_attached)
	# A key press against a wall cannot complete a movement task.
	player.position = Vector2(39,504)
	press("move_left")
	await frames(20)
	release("move_left")
	assert("left" not in level.tutorial.completed)
	player.position = Vector2(256,504)
	await frames(4)
	await walk_to(160)
	assert("left" in level.tutorial.completed)
	await use_interaction()
	assert("desk" in level.tutorial.completed)
	assert("blueprint" not in level.tutorial.completed)
	var count: int = level.tutorial.completed.size()
	await use_interaction()
	assert(level.tutorial.completed.size()==count)
	assert(not level.get_node("Props/ProsthesisBlueprint").activate())
	await walk_to(300)
	assert("right" in level.tutorial.completed)
	press("jump")
	await frames(3)
	release("jump")
	assert("jump" in level.tutorial.completed and player.position.y < 500)
	await frames(60)
	assert(player.is_on_floor())
	await walk_to(360)
	press("move_right")
	press("jump")
	await frames(3)
	release("jump")
	await frames(100)
	release("move_right")
	await frames(15)
	assert("obstacle" in level.tutorial.completed, "Obstacle traversal did not complete at " + str(player.position))
	# Early door entry cannot save or unlock the exit.
	var previous := player.position
	player.position = Vector2(level.door.position.x, 504)
	await frames(8)
	assert(not level.exit_started and not FileAccess.file_exists(slot))
	player.position = previous
	await frames(8)
	await walk_to(719)
	await use_interaction()
	assert("blueprint" in level.tutorial.completed and level.tutorial.can_exit())
	assert(level.get_node("ExitDoor/Status").text == "ACCESS GRANTED")
	assert(not game.get_node("UILayer/HUD").visible)
	print("PASS gameplay: real left/right displacement, jump, obstacle, out-of-order desk, blueprint, interaction range, deduplication, locked abilities, doors")
	# A failed save must leave the player in this level with no fade or transition.
	save.save_path = "user://missing-office-directory-%d/progress.json" % OS.get_process_id()
	await walk_to(level.door.position.x)
	await frames(8)
	assert(level.entry_failed and game.get_node("LevelHolder").get_child(0)==level)
	assert(not player.cinematic_locked and is_zero_approx(level.tutorial_ui.fade.modulate.a))
	save.save_path = slot
	await use_interaction()
	assert(FileAccess.file_exists(slot))
	var data: Dictionary = save.read_progress()
	assert(data.tutorial_complete and data.completed_tasks.size()==7)
	assert(data.next_scene.ends_with("area_2.tscn") and data.unlocked_abilities.is_empty() and data.available_hud.is_empty())
	assert(data.story_progress.prototype_planned and not data.story_progress.prosthesis_built)
	assert(game.continue_game())
	assert(game.current_level_path.ends_with("area_2.tscn"))
	# Existing saves from the original prologue acquire a destination.
	var old := data.duplicate(true)
	old.next_scene = ""
	old.spawn_id = ""
	assert(save.write_progress(old, slot + ".legacy"))
	assert(save.read_progress(slot + ".legacy").next_scene.ends_with("area_2.tscn"))
	var old_ending := data.duplicate(true)
	old_ending.current_level = "power_shaft"
	old_ending.next_scene = save.SHAFT_PATH
	old_ending.story_progress["power_shaft_cleared"] = true
	assert(save.write_progress(old_ending, slot + ".shaft"))
	var upgraded: Dictionary = save.read_progress(slot + ".shaft")
	assert(upgraded.next_scene.ends_with("windbreak.tscn"))
	assert(game.validate_story_destination(upgraded).is_empty())
	assert(save.write_progress(data, slot + ".legacy"))
	var damaged := FileAccess.open(slot + ".legacy", FileAccess.WRITE)
	damaged.store_string("truncated")
	damaged.close()
	assert(save.read_progress(slot + ".legacy").next_scene.ends_with("area_2.tscn"))
	assert(save.write_progress(data, slot + ".legacy"))
	for suffix in [".legacy", ".legacy.tmp", ".legacy.bak", ".shaft", ".shaft.tmp", ".shaft.bak"]:
		if FileAccess.file_exists(slot + suffix):
			DirAccess.remove_absolute(slot + suffix)
	# Falling in the restricted profile still restarts the same scene.
	game.start_new_game()
	await frames(3)
	var office = game.get_node("LevelHolder").get_child(0)
	office.player.position.y = office.player.fall_limit_y + 5.0
	await frames(4)
	assert(not is_instance_valid(office))
	print("PASS migration: legacy destination, damaged-file recovery and the office fall guard.")
	# Read from a fresh SaveManager object to exercise process-independent persistence.
	var reader := Node.new()
	reader.set_script(load("res://autoload/save_manager.gd"))
	assert(reader.read_progress(slot) == data)
	reader.free()
	var file := FileAccess.open(future_slot, FileAccess.WRITE)
	file.store_string('{"format_version":999}')
	file.close()
	assert(not save.write_progress(data, future_slot))
	assert(FileAccess.get_file_as_string(future_slot) == '{"format_version":999}')
	print("PASS save: failed-write guard, verified write/read, all story fields, future-version protection, actual workshop destination")
	# Test the continuation mechanism using an existing valid scene as a test destination.
	# This does NOT configure a fictional next story level in the shipped scene.
	data.next_scene = "res://scenes/levels/world_1/area_1_lab.tscn"
	data.spawn_id = "PlayerSpawn"
	assert(save.write_progress(data))
	assert(game.validate_story_destination(data).is_empty())
	game.show_menu()
	assert(game.continue_game())
	await frames(5)
	level = game.get_node("LevelHolder").get_child(0)
	assert(level.player.position.distance_to(level.get_node("PlayerSpawn").position)<1)
	print("PASS Continue: existing-scene fixture loaded at the validated spawn; the campaign destination was verified above")
	global.set_pause(true)
	assert(not level.tutorial_ui.visible and game.get_node("UILayer/Pause").visible)
	global.set_pause(false)
	assert(level.tutorial_ui.visible)
	game.show_menu()
	for suffix in ["", ".tmp", ".bak"]:
		if FileAccess.file_exists(slot + suffix): DirAccess.remove_absolute(slot + suffix)
	DirAccess.remove_absolute(future_slot)
	print("PASS OFFICE REGRESSION: all assertions passed; no user save was touched")
	quit()
