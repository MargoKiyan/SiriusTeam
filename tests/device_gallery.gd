extends "res://tests/trials_regression.gd"

var captured := {}
var snapshots := {}
var motion := 0
var previous_x := -1.0

func verify() -> void:
	shots = OS.get_environment("GALLERY")
	assert(not shots.is_empty())
	global = root.get_node("Global")
	saves = root.get_node("SaveManager")
	saves.save_path = "user://art-%d.json" % OS.get_process_id()
	load("res://scenes/ui/settings/settings.gd").set("window_preference_loaded",true)
	game = load("res://main_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1152,648)
	await frames(12)
	await menu_key(KEY_ENTER)
	await frames(6)
	bind_level()
	tap_key(KEY_ENTER)
	await frames(20)
	await screenshot("orientation")
	for x in [151,299,360,663,719,930]:
		if x == 663: await jump_to(459)
		await walk_to(x)
		if x in [151,299,663,719]:
			check(level.selected_target != null)
			print("USE ", level.selected_target.name)
			tap_key(KEY_E)
			await frames(22)
			await screenshot("use-%d" % x)
			await frames(19)
	check(level.tutorial.can_exit())
	await screenshot("oak-open")
	await walk_to(level.door.position.x,500)
	await frames(70)
	bind_level()
	tap_key(KEY_ESCAPE)
	await frames(6)
	await screenshot("pause")
	await menu_key(KEY_DOWN)
	await menu_key(KEY_ENTER)
	await frames(5)
	await screenshot("settings")
	tap_key(KEY_ESCAPE)
	await frames(5)
	tap_key(KEY_ESCAPE)
	await frames(5)
	check(not paused)
	await verify_workshop()
	check(level.scene_file_path.ends_with("calibration.tscn"))
	check(not level.has_node("Environment16"))
	game.load_level(WORKSHOP)
	bind_level()
	level._fit_prototype(false)
	await frames(5)
	player.reset_at(Vector2(400,134))
	level.camera.reset_tracking()
	await frames(5)
	await screenshot("zoom28")
	level.camera.zoom = Vector2(3,3)
	await frames(5)
	await screenshot("zoom30")
	level.camera.zoom = Vector2(2.8,2.8)
	var drone = level.get_node("TestDrone")
	player.reset_at(Vector2(drone.position.x-24,134))
	level.camera.reset_tracking()
	for tick in 130:
		await frames(1)
		if drone.state == 2: await screenshot("charging")
		if level.respawn_pending:
			await screenshot("contact")
			break
	check(level.respawn_pending,"Expected drone contact")
	await frames(32)
	check(not level.respawn_pending)
	await screenshot("recovered")
	for required in ["strike","charging","contact","recovered","spring","dash","energy-4","withdraw","respawn","freight-open","oak-open"]:
		check(captured.has(required),required)
	game.show_menu()
	await frames(40)
	var log_file := FileAccess.open(shots.path_join("runtime.tsv"),FileAccess.WRITE)
	for key in snapshots: log_file.store_line(key+"\t"+snapshots[key])
	log_file.close()
	print("Visual samples ",captured.keys()," nodes ",snapshots.size())
	for suffix in ["", ".tmp", ".bak"]:
		if FileAccess.file_exists(saves.save_path+suffix): DirAccess.remove_absolute(saves.save_path+suffix)
	completed = true
	await global.audio.shutdown()
	quit()

func frames(count: int) -> void:
	for i in count:
		await super.frames(1)
		if not is_instance_valid(level) or not level.is_inside_tree() or level.scene_file_path != WORKSHOP: continue
		var barrier = level.get_node("AccessBarrier")
		if barrier.visible and barrier.position.y < 151: await screenshot("withdraw")
		if not barrier.visible: await screenshot("open")
		if player.is_dashing: await screenshot("dash")
		if level.respawn_pending: await screenshot("trip")
		if level.message.begins_with("Back at") and level.get_node("RoomUI/Flash").color.a < 0.02: await screenshot("respawn")
		if level.get_node("LiftCoil").pressed_for > 0.08: await screenshot("spring")
		if level.has_node("TestDrone") and level.get_node("TestDrone").state == 3: await screenshot("venting")
		if player.is_attacking: await screenshot("strike")
		if global.energy_cells > 0: await screenshot("energy-%d"%global.energy_cells)
		if player.position.x > 942: await screenshot("freight-open")
		if player.position.x > 780: await screenshot("cargo")
		var camera: Camera2D = player.get_node("Camera2D")
		var x := camera.get_screen_center_position().x
		if x>237 and x>previous_x+2 and motion<5:
			print("Pan ",camera.zoom," ",x," ",root.canvas_transform.origin)
			await screenshot("pan-%d"%motion)
			motion+=1
			previous_x = x

func screenshot(label: String) -> void:
	if captured.has(label): return
	captured[label] = true
	await super.screenshot(label)
	for node in game.find_children("*","CanvasItem",true,false):
		if not node.is_visible_in_tree() or node.modulate.a == 0: continue
		if not (node is Control or node is Sprite2D or node is AnimatedSprite2D or node is TileMapLayer or node.has_method("_draw")): continue
		var tex := ""
		if node is Sprite2D or node is TextureRect:
			if node.texture: tex = node.texture.resource_path
		if node is TileMapLayer: tex = node.tile_set.get_source(0).texture.resource_path
		if node is Label or node is Button: tex = node.text.replace("\n"," ").left(64)
		var entry := str(game.get_path_to(node))+"\t"+node.get_class()+"\t"+tex
		if not snapshots.has(entry): snapshots[entry] = label
