extends SceneTree

var hero

func _initialize() -> void:
	call_deferred("verify")

func verify() -> void:
	var deck := StaticBody2D.new()
	deck.collision_layer = 256
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(480, 20)
	collider.position = Vector2(240, 110)
	collider.shape = shape
	deck.add_child(collider)
	root.add_child(deck)
	var anchor := Node2D.new()
	anchor.position = Vector2(146, 0)
	anchor.set_script(load("res://scenes/objects/trials/grapple_anchor.gd"))
	root.add_child(anchor)
	hero = load("res://scenes/entities/player/player.tscn").instantiate()
	hero.position = Vector2(52, 92)
	hero.fall_limit_y = 900
	root.add_child(hero)
	var remapped := InputEventKey.new()
	remapped.physical_keycode = KEY_G
	InputMap.action_erase_events("charge")
	InputMap.action_add_event("charge", remapped)
	for i in 12:
		await physics_frame
	key(KEY_D, true)
	key(KEY_SPACE, true)
	for i in 10:
		await physics_frame
	key(KEY_SPACE, false)
	key(KEY_G, true)
	for i in 22:
		await physics_frame
	if hero.grapple.anchor != anchor or hero.position.x < 105.0:
		push_error("Movement lab: the forward anchor did not pull the hero. %s" % hero.position)
		quit(1)
		return
	var from: Vector2 = hero.position
	key(KEY_G, false)
	for i in 6:
		await physics_frame
	if is_instance_valid(hero.grapple.anchor) or hero.position.x < from.x + 8.0:
		push_error("Movement lab: releasing should carry forward momentum. %s -> %s" % [from, hero.position])
		quit(1)
		return
	var dash_start: Vector2 = hero.position
	key(KEY_W, true)
	key(KEY_X, true)
	for i in 9:
		await physics_frame
	if hero.position.x < dash_start.x + 30.0 or hero.position.y > dash_start.y - 30.0 or hero.can_dash:
		push_error("Movement lab: diagonal dash failed or recharged early. %s -> %s" % [dash_start, hero.position])
		quit(1)
		return
	key(KEY_D, false)
	key(KEY_W, false)
	key(KEY_X, false)
	print("PASS movement lab: release %s, carried %s, diagonal dash %s" % [from, dash_start - from, hero.position - dash_start])

	var early := await release_landing(9)
	var late := await release_landing(21)
	if not early.is_finite() or not late.is_finite() or late.x < early.x + 60.0:
		push_error("Release timings should reach different landings: %s and %s" % [early, late])
		quit(1)
		return
	print("PASS release timing: early landing %s, late landing %s" % [early, late])

	hero.reset_at(Vector2(39, 43))
	await ticks(7)
	key(KEY_D, true)
	key(KEY_X, true)
	key(KEY_X, false)
	await ticks(7)
	key(KEY_G, true)
	await ticks(6)
	if hero.grapple.anchor != anchor:
		push_error("A tether request during the dash exit should catch the forward ring.")
		quit(1)
		return
	var release_x: float = hero.position.x
	key(KEY_G, false)
	await ticks(5)
	key(KEY_D, false)
	if is_instance_valid(hero.grapple.anchor) or hero.position.x < release_x + 4.0:
		push_error("Releasing the tether after a dash should keep forward motion.")
		quit(1)
		return
	print("PASS dash into a buffered tether and release with forward momentum.")

	var wall := StaticBody2D.new()
	wall.position = Vector2(105, 44)
	wall.collision_layer = 256
	var wall_shape := RectangleShape2D.new()
	wall_shape.size = Vector2(14, 110)
	var wall_collider := CollisionShape2D.new()
	wall_collider.shape = wall_shape
	wall.add_child(wall_collider)
	root.add_child(wall)
	var overhead := make_ring(Vector2(79, -36))
	make_ring(Vector2(37, -12))
	hero.reset_at(Vector2(89, 60))
	key(KEY_D, true)
	key(KEY_W, true)
	await ticks(7)
	if not hero.wall_attached:
		push_error("Expected a wall grip before jumping into the cable route.")
		quit(1)
		return
	key(KEY_SPACE, true)
	await ticks(5)
	key(KEY_D, false)
	key(KEY_G, true)
	await ticks(3)
	if hero.grapple.anchor != overhead:
		push_error("Aiming up after the wall push should select the overhead ring.")
		quit(1)
		return
	key(KEY_SPACE, false)
	key(KEY_W, false)
	key(KEY_G, false)
	print("PASS wall push-off into the aimed ring with two available targets.")

	hero.reset_at(Vector2(89, 60))
	key(KEY_D, true)
	key(KEY_W, true)
	await ticks(7)
	key(KEY_SPACE, true)
	await ticks(5)
	key(KEY_SPACE, false)
	if hero.wall_attached or hero.position.x > 80.0:
		push_error("Holding toward the wall should not cancel the push-off.")
		quit(1)
		return
	for i in 45:
		await ticks(1)
		if hero.wall_attached or hero.is_on_floor():
			break
	key(KEY_D, false)
	key(KEY_W, false)
	if not hero.wall_attached or hero.is_on_floor():
		push_error("The wall should be available again after steering back in the air.")
		quit(1)
		return
	print("PASS wall regrip after push-off with the wall direction held.")
	quit()

func release_landing(hold_frames: int) -> Vector2:
	hero.reset_at(Vector2(52, 92))
	await ticks(7)
	key(KEY_D, true)
	key(KEY_SPACE, true)
	await ticks(10)
	key(KEY_SPACE, false)
	key(KEY_G, true)
	await ticks(hold_frames)
	var latched := is_instance_valid(hero.grapple.anchor)
	key(KEY_G, false)
	for i in 105:
		await physics_frame
		if hero.is_on_floor() and not is_instance_valid(hero.grapple.anchor):
			break
	key(KEY_D, false)
	return hero.position if latched and hero.is_on_floor() else Vector2.INF

func make_ring(point: Vector2) -> Node2D:
	var ring := Node2D.new()
	ring.position = point
	ring.set_script(load("res://scenes/objects/trials/grapple_anchor.gd"))
	root.add_child(ring)
	return ring

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()
