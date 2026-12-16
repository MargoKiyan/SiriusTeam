extends SceneTree
var global: Node
func _initialize():
	call_deferred("verify")
func press(p: Node, action: String) -> void:
	Input.action_press(action)
	var event = InputEventAction.new()
	event.action = action
	event.pressed = true
	p._unhandled_input(event)
func release(action: String) -> void:
	Input.action_release(action)
func verify():
	global = root.get_node("Global")
	var game = load("res://main_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.start_new_game()
	await process_frame
	var level = game.get_node("LevelHolder").get_child(0)
	assert(level.has_node("TutorialController"))
	level.finish_intro()
	var p = level.player
	# Explicitly exercise the preserved non-story profile here.
	p.story_limited = false
	assert(is_instance_valid(p) and p.fall_limit_y > level.ground_y)
	for i in 90:
		await physics_frame
	assert(is_instance_valid(p) and p.is_on_floor())
	p.set_physics_process(false)
	press(p,"move_left")
	p._physics_process(1.0/60)
	assert(p.direction == -1 and p.velocity.x < 0)
	press(p,"move_right")
	p._physics_process(1.0/60)
	assert(p.direction == 1 and p.velocity.x > 0)
	release("move_right")
	p._physics_process(1.0/60)
	assert(p.direction == -1 and p.velocity.x < 0)
	press(p,"move_right")
	p.start_attack()
	assert(p.attack_direction == 1)
	var attack_pos = p.position
	press(p,"move_left")
	press(p,"jump")
	p.charge_dash(Vector2.LEFT)
	for i in 20:
		p._physics_process(1.0/60)
		assert(p.is_attacking and p.position.is_equal_approx(attack_pos))
		assert(p.attack_direction == 1 and p.jump_buffer <= 0 and not p.is_dashing)
	release("jump")
	for i in 10:
		p._physics_process(1.0/60)
	assert(not p.is_attacking and p.direction == -1 and p.velocity.x < 0)
	release("move_left")
	p._physics_process(1.0/60)
	assert(p.direction == 1)
	release("move_right")
	p.charge_dash(Vector2.RIGHT)
	assert(p.is_dashing and not p.can_dash)
	for i in 12:
		p._physics_process(1.0 / 60.0)
	assert(not p.is_dashing and p.can_dash)
	p.velocity = Vector2.ZERO
	p.direction = 0
	p._physics_process(1.0/60)
	assert(p.position.is_finite())
	# A single jump must consume its buffer, rather than firing every frame.
	p.jump_buffer = 0.1
	p._physics_process(1.0/60)
	assert(p.jump_buffer == 0.0 and p.velocity.y < 0)
	var hud = game.get_node("UILayer/HUD")
	hud.configure_for_level(true)
	p.can_dash = false
	hud._process(0.016)
	assert(hud.dash_label.text == "LAND TO RECHARGE")
	assert(is_zero_approx(hud.dash_bar.value))
	# Respawn reloads the same lab without returning to the menu.
	p.position.y = p.fall_limit_y + 1
	p._physics_process(1.0/60)
	await process_frame
	await process_frame
	level = game.get_node("LevelHolder").get_child(0)
	assert(level.has_node("TutorialController") and global.is_game_started)
	level.finish_intro()
	p = level.player
	p.story_limited = false
	p.set_physics_process(false)
	game.restart_level()
	await process_frame
	level = game.get_node("LevelHolder").get_child(0)
	assert(level.has_node("TutorialController"))
	level.finish_intro()
	p = level.player
	p.story_limited = false
	p.set_physics_process(false)
	var coin = load("res://scenes/objects/collectibles/coin.tscn").instantiate()
	root.add_child(coin)
	coin._on_body_entered(p)
	coin._on_body_entered(p)
	assert(global.energy_cells == 1)
	for i in 3:
		global.add_energy_cell()
	# Legacy energy exit remains reusable outside the story office.
	var legacy_exit = load("res://scenes/levels/area_exit.tscn").instantiate()
	root.add_child(legacy_exit)
	legacy_exit.open()
	assert(legacy_exit.is_open)
	global.set_pause(true)
	assert(game.get_node("UILayer/Pause").visible)
	global.set_pause(false)
	legacy_exit._on_body_entered(p)
	legacy_exit._on_body_entered(p)
	await process_frame
	await process_frame
	assert(global.is_game_started and global.current_level == 1 and game.current_level_path.ends_with("area_2.tscn"))
	game.start_new_game()
	await process_frame
	assert(game.get_node("LevelHolder").get_child(0).has_node("TutorialController"))
	game.show_menu()
	assert(not global.is_game_started and game.get_node("LevelHolder").get_child_count() == 0)
	legacy_exit.queue_free()
	# Preserve wall movement, reverse playback and stationary grip after combat changes.
	var solo = load("res://scenes/entities/player/player.tscn").instantiate()
	root.add_child(solo)
	solo.set_physics_process(false)
	var animator = solo.get_node("PlayerAnimator")
	animator.set_process(false)
	solo.landed.emit(110.0)
	assert(not animator.dust.visible)
	solo.landed.emit(295.0)
	var contact = animator.dust.global_position
	assert(animator.dust.visible and animator.dust.modulate.a <= 0.5)
	solo.position.x += 8
	solo.landed.emit(295.0)
	assert(animator.dust.global_position == contact)
	assert(animator.find_children("LandingDust*", "Sprite2D", false, false).size() == 1)
	await ticks(15)
	assert(not animator.dust.visible)
	print("PASS: soft landing, single stationary dust puff, no duplicate and fade.")
	for side in [-1, 1]:
		var wall = StaticBody2D.new()
		wall.position = Vector2(side * 16, -200)
		wall.collision_layer = 256
		var shape = RectangleShape2D.new()
		shape.size = Vector2(16, 2000)
		var collision = CollisionShape2D.new()
		collision.shape = shape
		wall.add_child(collision)
		root.add_child(wall)
		solo.position = Vector2(0,-200)
		solo.velocity = Vector2.ZERO
		solo.is_attacking = false
		await physics_frame
		await physics_frame
		press(solo,"move_up")
		solo._physics_process(1.0/60)
		animator._process(0.016)
		assert(solo.wall_attached and solo.velocity.y < 0)
		assert(animator.sprite.flip_h == (side == -1))
		var suffix := "_far.png" if side == -1 else ".png"
		assert(animator.pose.texture.resource_path.ends_with("motion"+suffix))
		assert(animator.sprite.texture.atlas.resource_path.ends_with("hero"+suffix))
		for key in animator.animation_player.get_animation_list():
			var clip = animator.animation_player.get_animation(key)
			for index in clip.track_get_key_count(0):
				var frame = clip.track_get_key_value(0,index)
				assert(frame.atlas.resource_path.ends_with("_far.png") == (side == -1))
		print("PASS: fitted atlas direction ",side)
		animator.animation_player.seek(0.4,true)
		release("move_up")
		press(solo,"move_down")
		solo._physics_process(1.0/60)
		animator._process(0.016)
		animator.animation_player.advance(0.1)
		assert(solo.velocity.y > 0 and is_equal_approx(animator.animation_player.current_animation_position,0.3))
		release("move_down")
		solo._physics_process(1.0/60)
		animator._process(0.016)
		var held = solo.position
		solo._physics_process(1.0/60)
		assert(solo.position.is_equal_approx(held))
		solo.start_attack()
		press(solo,"move_up")
		solo._physics_process(1.0/60)
		assert(solo.position.is_equal_approx(held))
		release("move_up")
		solo.is_attacking = false
		var toward := "move_right" if side == 1 else "move_left"
		press(solo, toward)
		press(solo, "jump")
		for i in 5:
			solo._physics_process(1.0 / 60.0)
		assert((solo.position.x - held.x) * side < -10.0 and solo.wall_jump_lock > 0.0)
		release(toward)
		release("jump")
		solo.wall_jump_lock = 0.0
		wall.queue_free()
		await physics_frame
		await physics_frame
	# An airborne dash cannot be repeated, even after the dash animation ends.
	solo.position = Vector2(0, -350)
	solo.velocity = Vector2.ZERO
	solo._physics_process(1.0 / 60.0)
	solo.charge_dash(Vector2(1, -1))
	assert(solo.is_dashing and solo.air_dash_used and solo.velocity.y < 0.0)
	for i in 14:
		solo._physics_process(1.0 / 60.0)
	solo.charge_dash(Vector2.RIGHT)
	assert(not solo.is_dashing and not solo.can_dash)
	solo.queue_free()
	print("PASS: wall push-off with held direction, one dash per airtime, landing refill, dash HUD, pause and replay.")
	game.queue_free()
	await process_frame
	var timing_passed := await verify_jump_timing()
	quit(0 if timing_passed else 1)

func verify_jump_timing() -> bool:
	var floor_body := add_solid(Vector2(0, 8), Vector2(256, 16))
	var actor = load("res://scenes/entities/player/player.tscn").instantiate()
	actor.fall_limit_y = 700.0
	root.add_child(actor)

	actor.reset_at(Vector2(78, -9))
	await ticks(5)
	key_event(KEY_SHIFT, true)
	key_event(KEY_D, true)
	await ticks(10)
	var brake_at: float = actor.position.x
	assert(actor.velocity.x > 190.0)
	key_event(KEY_D, false)
	await ticks(7)
	assert(actor.is_on_floor() and actor.position.x - brake_at < 8.0 and absf(actor.velocity.x) < 0.1,
		"Releasing the run near a lip should brake before the edge.")
	key_event(KEY_SHIFT, false)

	actor.reset_at(Vector2(116, -9))
	await ticks(5)
	assert(actor.is_on_floor())
	key_event(KEY_D, true)
	for i in 30:
		if not actor.is_on_floor():
			break
		await physics_frame
	assert(not actor.is_on_floor())
	await ticks(2)
	key_event(KEY_SPACE, true)
	await ticks(2)
	assert(actor.velocity.y < -150.0, "A jump two ticks off the edge should still fire.")
	key_event(KEY_SPACE, false)
	key_event(KEY_D, false)

	actor.reset_at(Vector2(116, -9))
	await ticks(5)
	key_event(KEY_D, true)
	for i in 30:
		if not actor.is_on_floor():
			break
		await physics_frame
	await ticks(11)
	key_event(KEY_SPACE, true)
	await ticks(2)
	assert(actor.velocity.y > 0.0, "Coyote time must expire after leaving a ledge.")
	key_event(KEY_D, false)
	key_event(KEY_SPACE, false)

	actor.reset_at(Vector2(0, -24))
	actor.velocity.y = 160.0
	await ticks(1)
	key_event(KEY_SPACE, true)
	await ticks(10)
	assert(actor.position.y < -14.0 and actor.velocity.y < 0.0, "The early press should jump on landing.")
	key_event(KEY_SPACE, false)

	var heights: Array[float] = []
	for held in [3, 25]:
		actor.reset_at(Vector2(0, -9))
		await ticks(5)
		key_event(KEY_SPACE, true)
		var peak: float = actor.position.y
		for i in 45:
			if i == held:
				key_event(KEY_SPACE, false)
			await physics_frame
			peak = minf(peak, actor.position.y)
		heights.append(peak)
	assert(heights[0] - heights[1] > 25.0, "A held jump should rise higher than a short tap.")

	var corner := add_solid(Vector2(22, -43), Vector2(24, 10))
	actor.reset_at(Vector2(5, -9))
	await ticks(6)
	key_event(KEY_SPACE, true)
	await ticks(10)
	assert(actor.position.y < -32.0 and actor.position.x >= 2.0, "The jump should clear a grazed ceiling corner.")
	key_event(KEY_SPACE, false)
	corner.queue_free()

	var wall := add_solid(Vector2(62, -24), Vector2(16, 48))
	actor.reset_at(Vector2(26, -9))
	await ticks(5)
	var dash_keys := InputMap.action_get_events("dash")
	InputMap.action_erase_events("dash")
	var replacement := InputEventKey.new()
	replacement.physical_keycode = KEY_K
	InputMap.action_add_event("dash", replacement)
	key_event(KEY_K, true, true)
	assert(not actor.is_dashing, "An auto-repeat must not start a dash.")
	key_event(KEY_K, false)
	await ticks(2)
	key_event(KEY_K, true)
	assert(actor.is_dashing)
	key_event(KEY_K, false)
	await ticks(6)
	assert(not actor.is_dashing and actor.position.x <= 47.1, "A dash should stop on the wall.")
	key_event(KEY_A, true)
	await ticks(5)
	assert(actor.velocity.x < -20.0, "Movement should resume toward the opposite direction after a dash hit.")
	key_event(KEY_A, false)

	actor.reset_at(Vector2(0, -20))
	actor.velocity.y = 150.0
	await ticks(1)
	assert(not actor.is_on_floor())
	actor.air_dash_used = true
	actor.can_dash = false
	key_event(KEY_D, true)
	key_event(KEY_K, true)
	key_event(KEY_K, false)
	assert(not actor.is_dashing and actor.dash_buffer > 0.0)
	await ticks(6)
	assert(actor.is_dashing, "A remapped dash requested just before landing should fire on recharge.")
	key_event(KEY_D, false)

	InputMap.action_erase_events("dash")
	for event in dash_keys:
		InputMap.action_add_event("dash", event)
	actor.queue_free()
	wall.queue_free()
	floor_body.queue_free()
	print("PASS: edge braking, coyote time and expiry, buffered jump and dash, tap/held height, ceiling corner, remapping and steering after impact.")
	return true

func add_solid(at: Vector2, size: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.collision_layer = 256
	body.position = at
	var hitbox := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	hitbox.shape = shape
	body.add_child(hitbox)
	root.add_child(body)
	return body

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func key_event(code: Key, down: bool, echo := false) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	event.echo = echo
	Input.parse_input_event(event)
	Input.flush_buffered_events()
