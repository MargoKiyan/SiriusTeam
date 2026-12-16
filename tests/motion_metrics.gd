extends SceneTree

const LIFT = preload("res://scenes/objects/trials/rail_lift.gd")

var actor

func _initialize() -> void:
	call_deferred("measure")

func measure() -> void:
	add_body(Vector2(0, 111), Vector2(1800, 22))
	actor = load("res://scenes/entities/player/player.tscn").instantiate()
	actor.fall_limit_y = 2000.0
	root.add_child(actor)
	var walk := await ground_brake(false)
	var run := await ground_brake(true)
	var tap := await jump_range(2)
	var high := await jump_range(54)
	var apex: float = actor.apex_gravity_scale
	actor.apex_gravity_scale = 1.0
	var steady_gravity := await jump_range(54)
	actor.apex_gravity_scale = apex
	var burst := await jump_range(54, 21)
	var free := await dash_exit(true)
	var neutral := await dash_exit(false)
	var left := await wall_jump(-1)
	var right := await wall_jump(1)
	var lift := await lift_departure()
	var walkoff := await lift_departure(false)
	var lip := await dash_lip(false)
	var hazard := await dash_lip(true)
	print("Ground brake (pixels, ticks) walk=%s run=%s" % [walk, run])
	print("Running jump (range, rise) tap=%s held=%s dash=%s" % [tap, high, burst])
	print("Apex comparison (range, rise) gravity x1=%s gravity x%.2f=%s" % [steady_gravity, apex, high])
	print("Air dash (first exit vx, following 8-tick displacement) held=%s neutral=%s" % [free, neutral])
	print("Wall push (6-tick outward distance, maximum rise) left=%s right=%s" % [left, right])
	print("Lift (ride delta, vx on the jump) near docking=%s" % lift)
	print("Lift walk-off (vx before, vx after) = %s" % walkoff)
	print("Horizontal dash at a two-pixel lip (x reached) safe=%.2f hazardous=%.2f" % [lip, hazard])
	assert(walk.x < 4 and run.x < 10 and high.y > tap.y + 20.0)
	assert(left.x > 12 and right.x > 12 and lift.x > 45 and lift.y > 5.0)
	assert(high.x > steady_gravity.x + 3.0 and high.y < steady_gravity.y + 3.0)
	assert(free.x > 220.0 and neutral.y > 5.0 and neutral.y < 16.0)
	assert(walkoff.y > walkoff.x + 12.0 and lip > hazard + 10.0)
	var shots := OS.get_environment("PROSTHESIS_METRIC_SHOTS")
	if not shots.is_empty() and DisplayServer.get_name() != "headless":
		await capture_study(shots)
	quit()

func capture_study(folder: String) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	RenderingServer.set_default_clear_color(Color("293338"))
	var floor_edge := Polygon2D.new()
	floor_edge.polygon = PackedVector2Array([Vector2(-900, 100), Vector2(900, 100), Vector2(900, 350), Vector2(-900, 350)])
	floor_edge.color = Color("19252a")
	floor_edge.z_index = -1
	root.add_child(floor_edge)
	await place(Vector2(0, 92))
	key(KEY_D, true)
	key(KEY_SHIFT, true)
	await ticks(17)
	await save_pose(folder.path_join("run.png"))
	key(KEY_D, false)
	key(KEY_A, true)
	await ticks(2)
	await save_pose(folder.path_join("brake.png"))
	key(KEY_A, false)
	key(KEY_SHIFT, false)
	await place(Vector2(0, 92))
	key(KEY_SPACE, true)
	await ticks(4)
	await save_pose(folder.path_join("jump.png"))
	key(KEY_SPACE, false)
	key(KEY_D, true)
	key(KEY_X, true)
	key(KEY_X, false)
	await ticks(6)
	await save_pose(folder.path_join("dash.png"))
	key(KEY_D, false)

func save_pose(path: String) -> void:
	await process_frame
	RenderingServer.force_draw(false)
	assert(root.get_texture().get_image().save_png(path) == OK)

func ground_brake(running: bool) -> Vector2:
	await place(Vector2(0, 92))
	key(KEY_D, true)
	key(KEY_SHIFT, running)
	await ticks(16)
	var x: float = actor.position.x
	key(KEY_D, false)
	var elapsed := 0
	while elapsed < 24 and absf(actor.velocity.x) > 0.01:
		await physics_frame
		elapsed += 1
	key(KEY_SHIFT, false)
	return Vector2(actor.position.x - x, elapsed)

func jump_range(held_ticks: int, dash_tick := -1) -> Vector2:
	await place(Vector2(0, 92))
	key(KEY_SHIFT, true)
	key(KEY_D, true)
	await ticks(12)
	var launch: Vector2 = actor.position
	var peak := launch.y
	key(KEY_SPACE, true)
	for i in 110:
		if i == held_ticks:
			key(KEY_SPACE, false)
		if i == dash_tick:
			key(KEY_X, true)
			key(KEY_X, false)
		await physics_frame
		peak = minf(peak, actor.position.y)
		if i > 3 and actor.is_on_floor():
			break
	key(KEY_D, false)
	key(KEY_SHIFT, false)
	key(KEY_SPACE, false)
	return Vector2(actor.position.x - launch.x, launch.y - peak)

func dash_exit(held: bool) -> Vector2:
	await place(Vector2(0, -100))
	key(KEY_D, true)
	key(KEY_X, true)
	key(KEY_X, false)
	key(KEY_D, held)
	for i in 24:
		await physics_frame
		if not actor.is_dashing:
			break
	var velocity: float = actor.velocity.x
	var x: float = actor.position.x
	await ticks(8)
	key(KEY_D, false)
	return Vector2(velocity, actor.position.x - x)

func wall_jump(side: int) -> Vector2:
	var wall := add_body(Vector2(side * 100, 5), Vector2(16, 185))
	await place(Vector2(side * 84, 40))
	var toward := KEY_D if side > 0 else KEY_A
	key(toward, true)
	key(KEY_W, true)
	await ticks(9)
	assert(actor.wall_attached)
	var launch: Vector2 = actor.position
	key(KEY_SPACE, true)
	await ticks(6)
	var push: float = (launch.x - actor.position.x) * side
	key(toward, false)
	key(KEY_W, false)
	var peak: float = actor.position.y
	for i in 40:
		await physics_frame
		peak = minf(peak, actor.position.y)
	key(KEY_SPACE, false)
	wall.queue_free()
	return Vector2(push, launch.y - peak)

func lift_departure(jump_off := true) -> Vector2:
	var lift := LIFT.new()
	lift.position = Vector2(320, 38)
	lift.travel = Vector2(103, -28)
	lift.collision_layer = 512
	lift.dwell_time = 0.6
	lift.add_child(shape_at(Vector2(88, 8), true))
	root.add_child(lift)
	await place(Vector2(320 if jump_off else 348, 25))
	for i in 150:
		await physics_frame
		if jump_off and not lift.moving and lift.position.x > 410.0:
			break
		if not jump_off and lift.position.x > 394.0:
			break
	if not jump_off:
		key(KEY_D, true)
		var previous: float = actor.velocity.x
		for i in 30:
			previous = actor.velocity.x
			await physics_frame
			if not actor.is_on_floor():
				break
		key(KEY_D, false)
		lift.queue_free()
		return Vector2(previous, actor.velocity.x)
	var carried: float = actor.position.x - 320.0
	key(KEY_SPACE, true)
	await ticks(2)
	var impulse: float = actor.velocity.x
	key(KEY_SPACE, false)
	lift.queue_free()
	return Vector2(carried, impulse)

func dash_lip(dangerous: bool) -> float:
	var lip := add_body(Vector2(53, -87), Vector2(42, 18))
	lip.set_meta(&"dangerous_lip", dangerous)
	actor.reset_at(Vector2(0, -102))
	await ticks(1)
	key(KEY_D, true)
	key(KEY_X, true)
	key(KEY_X, false)
	await ticks(11)
	key(KEY_D, false)
	lip.queue_free()
	return actor.position.x

func add_body(point: Vector2, size: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = point
	body.collision_layer = 256
	body.add_child(shape_at(size))
	root.add_child(body)
	return body

func shape_at(size: Vector2, one_way := false) -> CollisionShape2D:
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collider.shape = shape
	collider.one_way_collision = one_way
	return collider

func place(point: Vector2) -> void:
	actor.reset_at(point)
	await ticks(7)

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()
