extends SceneTree

class Target extends Area2D:
	var hits := 0
	func take_hit() -> void:
		hits += 1

var failed := false

func check(ok: bool, reason: String) -> void:
	if not ok:
		failed = true
		push_error(reason)

func _initialize() -> void:
	call_deferred("run")

func frames(count: int) -> void:
	for i in count:
		await physics_frame

func collider(body: CollisionObject2D, span: Vector2) -> void:
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = span
	body.add_child(shape)

func run() -> void:
	var saves := root.get_node("SaveManager")
	var global := root.get_node("Global")
	var slot := "user://release-%d.json" % OS.get_process_id()
	saves.save_path = slot
	var game = load("res://main_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.start_practice(1)
	var office = game.level_holder.get_child(0)
	office._entered_door(office.player)
	check(not office.exit_started, "Intro triggered the exit")
	game.restart_level()
	await frames(4)
	game.next_level()
	var room = game.level_holder.get_child(0)
	var hero = room.player
	room._fit_prototype()
	await frames(28)
	var dummy := Target.new()
	collider(dummy, Vector2(9, 15))
	dummy.position = hero.position + Vector2(19, -8)
	room.add_child(dummy)
	var wall := StaticBody2D.new()
	wall.collision_layer = 256
	collider(wall, Vector2(2, 42))
	wall.position = hero.position + Vector2(11, -9)
	room.add_child(wall)
	await frames(3)
	hero.start_attack()
	await frames(32)
	check(dummy.hits == 0, "Strike crossed a wall")
	wall.queue_free()
	await frames(2)
	hero.start_attack()
	await frames(6)
	global.set_pause(true)
	var frozen: float = hero.attack_timer
	await frames(8)
	check(hero.attack_timer == frozen, "Attack advanced while paused")
	global.set_pause(false)
	await frames(27)
	check(dummy.hits == 1, "One swing must hit once")
	for dash in [false, true]:
		if dash:
			hero.charge_dash(Vector2.RIGHT)
		else:
			hero.start_attack()
		room._request_respawn(hero, "Test")
		room._request_respawn(hero, "Duplicate")
		await frames(22)
		check(not hero.is_attacking and not hero.is_dashing and not hero.cinematic_locked and hero.can_dash, "Return retained a combat lock")
	room.finishing = true
	room._request_respawn(hero, "Late hit")
	check(not room.respawn_pending, "Damage interrupted exit")
	hero.jump_buffer = 0.1
	hero.dash_buffer = 0.1
	root.focus_exited.emit()
	check(hero.jump_buffer == 0 and hero.dash_buffer == 0, "Input survived focus loss")
	game.start_practice(2)
	room = game.level_holder.get_child(0)
	hero = room.player
	await frames(5)
	check(hero.tether_borrowed and hero.grapple.attach(), "No practice reel at shaft entrance")
	hero.grapple.release()
	check(room.reel_calibrated and not hero.tether_borrowed, "Reel did not calibrate on release")
	await frames(2)
	var data := {"current_level":"scientist_office", "next_scene":game.CAMPAIGN.WORKSHOP, "spawn_id":"PlayerSpawn", "tutorial_complete":true, "completed_tasks":[], "story_progress":{}, "unlocked_abilities":[], "available_hud":[]}
	var bad := FileAccess.open(slot, FileAccess.WRITE)
	bad.store_string("incomplete")
	bad.close()
	check(saves.write_progress(data) and saves.read_progress().next_scene == game.CAMPAIGN.WORKSHOP, "Cannot recover a single broken save")
	data.next_scene = game.CAMPAIGN.SHAFT
	check(saves.write_progress(data) and game.continue_game(), "Shaft load failed")
	room = game.level_holder.get_child(0)
	await frames(5)
	check(room.player.grapple.attach(), "Loan unavailable after Continue")
	room.player.grapple.release()
	await frames(3)
	check("grapple" in saves.read_progress().unlocked_abilities and game.continue_game(), "Reel progress missing")
	room = game.level_holder.get_child(0)
	check(room.reel_calibrated and not room.player.tether_borrowed, "Continue forgot the calibrated reel")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(slot + ".bak"))
	var quarantined := false
	for name in DirAccess.get_files_at("user://"):
		if name.begins_with(slot.get_file() + ".damaged-"):
			quarantined = FileAccess.get_file_as_string("user://" + name) == "incomplete"
			DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + name))
	check(quarantined, "Original damaged save was not preserved")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
	if not failed:
		print("PASS: blocked strike, single hit, pause, attack/dash returns, duplicate and late triggers, focus, damaged slot quarantine, reel calibration and Continue")
	quit(int(failed))
