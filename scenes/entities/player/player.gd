extends CharacterBody2D
class_name PlatformerHeroController

signal story_motion(from: Vector2, to: Vector2, grounded: bool, commanded_jump: bool)
signal landed(impact: float)
signal dash_started(heading: Vector2)
signal jumped(from_wall: bool)

@export var speed := 96.0
@export var acceleration := 1675.0
@export var deceleration := 2590.0
@export var run_amplifier := 2.0
@export var jump_power := 325.0
@export_range(0.5, 1.0, 0.01) var apex_gravity_scale := 0.68
@export var wall_jump_power := 180.0
@export var wall_slide_speed := 58.0
@export var wall_climb_speed := 135.0
@export var dash_power := 430.0
@export_range(0.0, 0.2, 0.005) var coyote_seconds := 0.11
@export_range(0.01, 0.25, 0.005) var jump_buffer_seconds := 0.13
@export var fall_limit_y := 150.0
@export var story_limited := false

const WALL_COYOTE_TIME := 0.085
const DASH_BUFFER_TIME := 0.085
const DASH_TAPER_TIME := 0.058
const DASH_END_RATIO := 0.60
const GRAPPLE_BUFFER_TIME := 0.12
const WALL_JUMP_LOCK := 0.105
const RISE_GRAVITY := 900.0
const FALL_GRAVITY := 1200.0
const MAX_FALL_SPEED := 490.0
const JUMP_RELEASE_SPEED := 176.0
const APEX_SPEED := 30.0
const LIFT_MEMORY_TIME := 0.13

var respawning := false
var cinematic_locked := false
var interaction_hold := 0.0
var gait_phase := 0.0
var wall_climb := false
var wall_attached := false
var wall_normal := Vector2.ZERO
var coyote := 0.0
var wall_coyote := 0.0
var coyote_direction := 0.0
var jump_buffer := 0.0
var jump_can_cut := false
var wall_jump_lock := 0.0
var direction := 0.0
var current_direction := 0
var last_horizontal_pressed := 1
var can_dash := true
var air_dash_used := false
var is_dashing := false
var dash_direction := Vector2.ZERO
var dash_duration := 0.165
var dash_timer := 0.0
var dash_buffer := 0.0
var dash_recovery := 0.0
var lift_memory := 0.0
var lift_carry := 0.0
var lift_momentum := Vector2.ZERO
var buffered_dash_aim := Vector2.ZERO
var grapple_buffer := 0.0
var pulse_enabled := false
var pulse_cooldown := 0.0
var firing := false
var hurt_time := 0.0
var defeated := false
var is_attacking := false
var attack_timer := 0.0
@export_range(0.3, 0.8, 0.01) var attack_duration := 0.48
var struck := {}
var tether_enabled := true
var tether_borrowed := false
var strike_box := RectangleShape2D.new()
var attack_direction := 1.0
var attack_animation: StringName = &"attack_left"
var godmode := false

@onready var default_speed := speed
@onready var default_jump := jump_power
@onready var default_acceleration := acceleration
@onready var default_deceleration := deceleration
@onready var grapple = $Grapple


func _ready() -> void:
	strike_box.size = Vector2(20, 26)
	Global.pause_state_changed.connect(_clear_buffered_input)
	get_window().focus_exited.connect(_clear_buffered_input.bind(true))


func _clear_buffered_input(is_paused: bool) -> void:
	if is_paused:
		grapple_buffer = 0.0
		jump_buffer = 0.0
		dash_buffer = 0.0


# Probe a small gap as well: move_and_slide drops wall contact when standing still.
func get_climb_wall_normal() -> Vector2:
	if is_on_wall():
		for i in get_slide_collision_count():
			var contact := get_slide_collision(i)
			if is_climb_surface(contact.get_normal(), contact.get_collider()):
				return contact.get_normal()
	var facing = get_horizontal_facing()
	for side in [facing, -facing]:
		var collision = KinematicCollision2D.new()
		if test_move(global_transform, Vector2(side * 1.7, 0.0), collision):
			var normal = collision.get_normal()
			if is_climb_surface(normal, collision.get_collider()):
				return normal
	return Vector2.ZERO


func is_climb_surface(normal: Vector2, surface: Object = null) -> bool:
	# Walkable ramps are floor, even when a horizontal probe hits them.
	return (absf(normal.x) > 0.7 and normal.dot(up_direction) < cos(floor_max_angle) - 0.001
		and (surface == null or surface.get_meta(&"climbable", true)))


func update_wall_climb(grounded: bool) -> void:
	var climb_axis := Input.get_axis("move_up", "move_down")
	var input_toward_wall := get_horizontal_input() * wall_normal.x < 0.0
	var wants_grip := (input_toward_wall and velocity.y >= 0.0) or not is_zero_approx(climb_axis)
	if is_attacking:
		wall_attached = wall_attached and wall_normal != Vector2.ZERO
	else:
		wall_attached = (wall_normal != Vector2.ZERO
			and get_horizontal_input() * wall_normal.x <= 0.0
			and (wall_attached or wants_grip)
			and (not grounded or not is_zero_approx(climb_axis)))
	wall_climb = wall_attached and not is_attacking and not is_zero_approx(climb_axis)
	if wall_attached:
		velocity = Vector2(0.0, climb_axis * wall_climb_speed if wall_climb else 0.0)


func charge_dash(new_dash_direction: Vector2) -> void:
	if story_limited or cinematic_locked: return
	if is_attacking or is_dashing or air_dash_used or new_dash_direction.is_zero_approx():
		return

	is_attacking = false
	attack_timer = 0.0
	wall_climb = false
	wall_attached = false
	grapple.release(false)
	dash_direction = new_dash_direction.normalized()
	velocity = dash_direction * dash_power
	air_dash_used = true

	can_dash = false
	is_dashing = true
	dash_timer = dash_duration
	dash_buffer = 0.0
	dash_recovery = 0.0
	lift_carry = 0.0
	jump_can_cut = false
	wall_coyote = 0.0
	coyote = 0.0
	dash_started.emit(dash_direction)

func recharge_dash() -> void:
	air_dash_used = false
	can_dash = not is_dashing


func _unhandled_input(event: InputEvent) -> void:
	if cinematic_locked or respawning: return
	if event.is_action_pressed("move_left") and not event.is_echo():
		last_horizontal_pressed = -1
	elif event.is_action_pressed("move_right") and not event.is_echo():
		last_horizontal_pressed = 1
	if is_attacking: return
	if event.is_action_pressed("jump") and not event.is_echo():
		jump_buffer = jump_buffer_seconds

	if story_limited: return
	if event.is_action_pressed("dash") and not event.is_echo() and not is_dashing:
		var aim := Vector2(get_horizontal_input(), Input.get_axis("move_up", "move_down"))
		buffered_dash_aim = Vector2(get_horizontal_facing(), 0.0) if aim.is_zero_approx() else aim
		dash_buffer = DASH_BUFFER_TIME
		charge_dash(buffered_dash_aim)

	if pulse_enabled and event.is_action_pressed("pulse") and not event.is_echo() and pulse_cooldown <= 0 and not is_dashing:
		start_attack()
		firing = true
		pulse_cooldown = 0.86
	if event.is_action_pressed("attack_left"):
		start_attack(&"attack_left")

	if tether_enabled and event.is_action_pressed("charge") and not event.is_echo():
		grapple_buffer = GRAPPLE_BUFFER_TIME

	# Режим Бога для тестирования
	if OS.is_debug_build() and OS.get_environment("PROSTHESIS_DEBUG") == "1" and event.is_action_pressed("god_mode"):
		if not godmode:
			speed = 150.0
			jump_power = 360.0
			acceleration = 2100.0
			deceleration = 2300.0
			godmode = true
			print("GodMode Enabled")
		else:
			speed = default_speed
			jump_power = default_jump
			acceleration = default_acceleration
			deceleration = default_deceleration
			godmode = false
			print("GodMode Disabled")

	# Переход на следующий уровень в режиме Бога
	if event.is_action_pressed("skip") and godmode:
		var main := get_tree().current_scene
		if main != null and main.has_method("next_level"):
			main.next_level()


func get_horizontal_input() -> float:
	var left = Input.is_action_pressed("move_left")
	var right = Input.is_action_pressed("move_right")
	if left and right:
		return float(last_horizontal_pressed)
	if left:
		return -1.0
	if right:
		return 1.0
	return 0.0


func get_horizontal_facing() -> float:
	if is_attacking:
		return attack_direction
	var input_direction = get_horizontal_input()
	if not is_zero_approx(input_direction):
		return signf(input_direction)
	if current_direction != 0:
		return signf(current_direction)
	return -1.0 if $PlayerAnimator/Sprite2D.flip_h else 1.0


func start_attack(hand_animation: StringName = &"attack_left") -> void:
	if story_limited or cinematic_locked: return
	if is_attacking or is_dashing:
		return
	struck.clear()
	dash_buffer = 0.0
	grapple_buffer = 0.0
	attack_direction = get_horizontal_facing()
	current_direction = int(attack_direction)
	direction = 0
	velocity.x = 0.0
	velocity.y = maxf(velocity.y, 0.0)
	jump_buffer = 0.0
	jump_can_cut = false
	grapple.release(false)
	wall_climb = false
	attack_animation = hand_animation
	is_attacking = true
	attack_timer = 0.0


func update_attack(delta: float) -> void:
	if not is_attacking:
		return
	var previous_time = attack_timer
	attack_timer += delta
	# The extended arm frames are active; check throughout the strike.
	var hit_start = 0.06 if attack_animation == &"attack_left" else 0.24
	var hit_end = 0.24 if attack_animation == &"attack_left" else 0.42
	var duration_scale := attack_duration / 0.48
	if firing:
		if previous_time < 0.08 and attack_timer >= 0.08:
			get_parent().fire(global_position + Vector2(0,-10),Vector2(attack_direction,0),true)
		if attack_timer >= 0.32:
			firing = false
			is_attacking = false
		return
	if previous_time == 0.0:
		Global.audio.swing()
	if attack_timer >= hit_start * duration_scale and previous_time < hit_end * duration_scale:
		var origin := global_position + Vector2(0, -8)
		var query = PhysicsShapeQueryParameters2D.new()
		query.shape = strike_box
		query.transform = Transform2D(0, global_position + Vector2(17 * attack_direction, -8))
		query.collision_mask = 1
		query.collide_with_areas = true
		query.collide_with_bodies = false
		for hit in get_world_2d().direct_space_state.intersect_shape(query):
			var target := hit.collider as Area2D
			if not target.has_method("take_hit") or struck.has(target.get_instance_id()):
				continue
			var ray := PhysicsRayQueryParameters2D.create(origin, target.global_position, 256)
			if not get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
				continue
			struck[target.get_instance_id()] = true
			target.take_hit()
	if attack_timer >= attack_duration:
		is_attacking = false


func _physics_process(delta: float) -> void:
	if story_limited:
		_story_physics(delta)
		_check_fall_limit()
		return
	if cinematic_locked or respawning:
		return

	var grounded := is_on_floor() and velocity.y >= 0.0
	wall_jump_lock = maxf(0.0, wall_jump_lock - delta)
	dash_recovery = maxf(0.0, dash_recovery - delta)
	_sample_lift(grounded, delta)
	pulse_cooldown = maxf(0,pulse_cooldown-delta)
	hurt_time = maxf(0,hurt_time-delta)
	update_attack(delta)
	direction = 0.0 if is_attacking else get_horizontal_input()
	if direction != 0.0:
		current_direction = int(direction)
	if grounded and not is_dashing:
		recharge_dash()
		grapple.carry = 0.0
	if dash_buffer > 0.0:
		charge_dash(buffered_dash_aim)
		dash_buffer = maxf(dash_buffer - delta, 0.0)
	grapple.carry = maxf(0.0, grapple.carry - delta)
	var aim := Vector2(direction, Input.get_axis("move_up", "move_down")).normalized()
	if tether_enabled:
		grapple.scan(get_horizontal_facing(), aim, delta)
	if not Input.is_action_pressed("charge"):
		grapple_buffer = 0.0
	if grapple_buffer > 0.0 and not is_dashing and not is_attacking and not is_instance_valid(grapple.anchor):
		if grapple.attach():
			Global.audio.cue("ratchet", -5.0)
			wall_attached = false
			wall_climb = false
			jump_can_cut = false
			jump_buffer = 0.0
			coyote = 0.0
			wall_coyote = 0.0
			grapple_buffer = 0.0
	grapple_buffer = maxf(0.0, grapple_buffer - delta)
	if is_instance_valid(grapple.anchor):
		if Input.is_action_pressed("charge") and jump_buffer <= 0.0:
			set_collision_mask_value(10, true)
			var drop := velocity.y
			grapple.swing(delta, direction)
			if not grounded and is_on_floor():
				landed.emit(maxf(0.0, drop))
			_check_fall_limit()
			return
		jump_buffer = 0.0
		grapple.release()

	wall_normal = Vector2.ZERO
	if wall_jump_lock <= 0.0 and not is_dashing:
		wall_normal = get_climb_wall_normal()
	update_wall_climb(grounded)
	var dropping := not is_attacking and not wall_attached and Input.is_action_pressed("move_down")
	set_collision_mask_value(10, not dropping)
	if grounded:
		coyote = coyote_seconds
	else:
		coyote = maxf(0.0, coyote - delta)
	if wall_normal != Vector2.ZERO and not grounded:
		wall_coyote = WALL_COYOTE_TIME
		coyote_direction = wall_normal.x
	else:
		wall_coyote = maxf(0.0, wall_coyote - delta)

	var top_speed := speed * (run_amplifier if Input.is_action_pressed("run") else 1.0)
	var jumped_from_lift := false
	if not is_dashing:
		var floor_jump := grounded or coyote > 0.0
		var took_off := _consume_jump(grounded)
		jumped_from_lift = took_off and floor_jump and wall_jump_lock <= 0.0 and lift_memory > 0.0
		if not wall_attached and not grounded:
			_apply_gravity(delta)
			if wall_normal != Vector2.ZERO and direction * wall_normal.x < 0 and velocity.y > wall_slide_speed:
				velocity.y = wall_slide_speed
		if is_attacking or wall_attached:
			velocity.x = 0.0
		elif wall_jump_lock <= 0.0:
			var traction := acceleration if grounded else acceleration * 0.77
			if is_zero_approx(direction):
				traction = deceleration if grounded else deceleration * 0.61
				if dash_recovery > 0.0:
					traction = deceleration
				elif lift_carry > 0.0:
					traction *= 0.55
			elif direction * velocity.x < 0.0:
				traction *= 2.15
			if grapple.carry > 0.0 and direction * velocity.x > 0.0:
				traction *= 0.16
			elif grapple.carry > 0.20 and is_zero_approx(direction):
				traction *= 0.40
			velocity.x = move_toward(velocity.x, direction * top_speed, traction * delta)

		if jumped_from_lift:
			_inherit_lift()
		_apply_jump_cut()
		if velocity.y < 0.0 and not wall_attached:
			_correct_ceiling_corner(delta)
	else:
		var taper := clampf((dash_timer - delta) / DASH_TAPER_TIME, 0.0, 1.0)
		velocity = dash_direction * dash_power * lerpf(DASH_END_RATIO, 1.0, taper)
		_correct_dash_corner(delta)

	jump_buffer = maxf(0.0, jump_buffer - delta)
	var impact := velocity.y
	move_and_slide()
	if not grounded and is_on_floor():
		landed.emit(maxf(0.0, impact))
	elif grounded and not is_on_floor() and not is_dashing and not jumped_from_lift and lift_memory > 0.0:
		_inherit_lift()
	if is_dashing:
		_update_dash_motion(delta)
	_check_fall_limit()


func _consume_jump(grounded: bool) -> bool:
	if jump_buffer <= 0.0 or is_attacking:
		return false
	var from_wall := false
	if not grounded and wall_jump_lock <= 0.0 and (wall_normal != Vector2.ZERO or wall_coyote > 0.0):
		var push := wall_normal.x if wall_normal != Vector2.ZERO else coyote_direction
		velocity.x = signf(push) * wall_jump_power
		wall_jump_lock = WALL_JUMP_LOCK
		wall_attached = false
		wall_climb = false
		from_wall = true
	elif not grounded and (coyote <= 0.0 or velocity.y < 0.0):
		return false
	if wall_attached:
		wall_jump_lock = WALL_JUMP_LOCK
		wall_attached = false
		wall_climb = false
	velocity.y = -jump_power
	jump_can_cut = true
	jump_buffer = 0.0
	coyote = 0.0
	wall_coyote = 0.0
	jumped.emit(from_wall)
	return true


func _apply_gravity(delta: float) -> void:
	var gravity := RISE_GRAVITY if velocity.y < 0.0 else FALL_GRAVITY
	if not story_limited and jump_can_cut and absf(velocity.y) < APEX_SPEED and Input.is_action_pressed("jump"):
		gravity *= apex_gravity_scale
	velocity.y = minf(velocity.y + gravity * delta, MAX_FALL_SPEED)

func _apply_jump_cut() -> void:
	if not jump_can_cut:
		return
	if not Input.is_action_pressed("jump"):
		velocity.y = maxf(velocity.y, -JUMP_RELEASE_SPEED)
		jump_can_cut = false
	elif velocity.y >= APEX_SPEED:
		jump_can_cut = false

func _sample_lift(grounded: bool, delta: float) -> void:
	lift_memory = maxf(0.0, lift_memory - delta)
	lift_carry = 0.0 if grounded else maxf(0.0, lift_carry - delta)
	if grounded:
		var motion := get_platform_velocity()
		if motion.length_squared() > 42.0 * 42.0:
			lift_momentum = motion.limit_length(115.0)
			lift_memory = LIFT_MEMORY_TIME

func _inherit_lift() -> void:
	velocity += Vector2(lift_momentum.x, minf(0.0, lift_momentum.y)) * 0.72
	lift_memory = 0.0
	lift_carry = 0.095

func _correct_ceiling_corner(delta: float) -> void:
	var rise := Vector2(0.0, velocity.y * delta)
	if not test_move(global_transform, rise):
		return
	var preferred := direction if direction != 0.0 else float(last_horizontal_pressed)
	for distance in [1.0, 2.0, 3.0]:
		for side in [preferred, -preferred]:
			var shift := Vector2(side * distance, 0.0)
			if not test_move(global_transform, shift) and not test_move(global_transform.translated(shift), rise):
				global_position += shift
				return


func _correct_dash_corner(delta: float) -> void:
	if absf(dash_direction.y) > 0.05:
		return
	var contact := KinematicCollision2D.new()
	var step := velocity * delta
	if not test_move(global_transform, step, contact):
		return
	var surface := contact.get_collider()
	if surface != null and surface.get_meta(&"dangerous_lip", false):
		return
	for height in [1.0, 2.0, 3.0]:
		var lift := Vector2(0.0, -height)
		if not test_move(global_transform, lift) and not test_move(global_transform.translated(lift), step):
			global_position += lift
			return

func _update_dash_motion(delta: float) -> void:
	dash_timer = maxf(dash_timer - delta, 0.0)
	var hit_wall := is_on_wall() and get_wall_normal().dot(dash_direction) < -0.25
	if dash_timer > 0.0 and not hit_wall and not is_on_ceiling():
		return
	dash_timer = 0.0
	is_dashing = false
	if is_on_floor():
		recharge_dash()
	elif not hit_wall:
		dash_recovery = 0.11
	can_dash = not air_dash_used


func launch_upward(launch_speed: float) -> void:
	if cinematic_locked or is_dashing or is_attacking or not is_on_floor() or velocity.y < 0.0:
		return
	velocity.y = -launch_speed
	jump_buffer = 0.0
	jump_can_cut = false
	coyote = 0.0


func reset_at(point: Vector2) -> void:
	pulse_cooldown = 0
	hurt_time = 0
	firing = false
	defeated = false
	global_position = point
	reset_physics_interpolation()
	velocity = Vector2.ZERO
	respawning = false
	struck.clear()
	is_dashing = false
	air_dash_used = false
	dash_timer = 0.0
	dash_buffer = 0.0
	dash_recovery = 0.0
	lift_memory = 0.0
	lift_carry = 0.0
	lift_momentum = Vector2.ZERO
	can_dash = true
	grapple_buffer = 0.0
	grapple.release(false)
	grapple.candidate = null
	grapple.previous_anchor = null
	grapple.regrip_time = 0.0
	grapple.catch_flash = 0.0
	grapple.release_flash = 0.0
	is_attacking = false
	attack_timer = 0.0
	wall_attached = false
	wall_climb = false
	wall_jump_lock = 0.0
	jump_buffer = 0.0
	coyote = 0.0
	wall_coyote = 0.0
	wall_normal = Vector2.ZERO
	jump_can_cut = false
	direction = 0.0
	set_collision_mask_value(10, true)
	interaction_hold = 0.0
	$Camera2D.reset_tracking()

func _check_fall_limit() -> void:
	if position.y > fall_limit_y and not respawning:
		respawning = true
		set_physics_process(false)
		var scene = get_tree().current_scene
		if scene != null and scene.has_method("restart_level"):
			scene.call_deferred("restart_level")
		elif scene != null:
			Global.reset_level_data()
			get_tree().call_deferred("reload_current_scene")

func _story_physics(delta: float) -> void:
	var before := global_position
	var grounded := is_on_floor()
	var did_jump := false
	interaction_hold = maxf(0.0, interaction_hold - delta)
	wall_attached = false
	wall_climb = false
	is_dashing = false
	is_attacking = false
	coyote = coyote_seconds if grounded else maxf(0.0, coyote - delta)
	direction = 0.0 if cinematic_locked or interaction_hold > 0.0 else get_horizontal_input()
	gait_phase = fmod(gait_phase + delta, 0.92) if direction != 0.0 and grounded else 0.0
	# A brief hesitation on the affected leg, with the same responsive controls.
	var walking_speed := 86.0 * (0.87 if gait_phase < 0.24 else 1.0)
	var traction := 1250.0 if direction == 0.0 or direction * velocity.x < 0.0 else 980.0
	velocity.x = move_toward(velocity.x, direction * walking_speed, traction * delta)
	_apply_gravity(delta)
	if not cinematic_locked and interaction_hold <= 0.0 and jump_buffer > 0.0 and coyote > 0.0:
		velocity.y = -245.0
		jump_can_cut = true
		jump_buffer = 0.0
		coyote = 0.0
		did_jump = true
		jumped.emit(false)
	_apply_jump_cut()
	jump_buffer = 0.0 if cinematic_locked else maxf(0.0, jump_buffer - delta)
	var impact := velocity.y
	move_and_slide()
	if not grounded and is_on_floor() and impact >= 140.0:
		landed.emit(impact)
	if direction != 0.0:
		current_direction = int(direction)
	if not cinematic_locked:
		story_motion.emit(before, global_position, is_on_floor(), did_jump)
