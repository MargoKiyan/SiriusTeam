extends Node2D

const IMPACT = preload("res://scenes/objects/trials/impact.gd")
const FITTED := "res://assets/game_assets/main_character/fitted/"
const FITTED_SHEETS := {
	"ggmain.png": [preload(FITTED+"hero.png"),preload(FITTED+"hero_far.png")],
	"walk-sheet.png": [preload(FITTED+"walk.png"),preload(FITTED+"walk_far.png")],
	"fight-sheet.png": [preload(FITTED+"strike.png"),preload(FITTED+"strike_far.png")],
}
const FITTED_MOTION := [preload(FITTED+"motion.png"),preload(FITTED+"motion_far.png")]
const DUST := preload(FITTED+"dust.png")
var outfit_frames: Dictionary = {}
var far_side := false
@onready var dust := Sprite2D.new()
var dust_time := 0.0
const DUST_DURATION := 0.20
const RUN_STRIDE := 86.0
const RUN_FIRST_FRAME := 21
const RUN_FRAMES := 8

@export var player_controller : PlatformerHeroController
@export var animation_player : AnimationPlayer
@export var sprite : Sprite2D

var active_animation: StringName = &""
var climb_position = 0.0
var landing_time := 0.0
var hard_landing := false
var foot_distance := 0.0
var step_travel := 0.0
@onready var base_sprite_position = sprite.position
@onready var pose: Sprite2D = $MotionPose

@onready var original_motion := pose.texture
@onready var original_library := animation_player.get_animation_library("")
var fitted := false

# Only clone animation tracks and atlas windows. Textures stay shared across rooms.
func _fitted_library() -> AnimationLibrary:
	var result := AnimationLibrary.new()
	for key in original_library.get_animation_list():
		var clip := original_library.get_animation(key).duplicate(false) as Animation
		var track := clip.find_track(^"PlayerAnimator/Sprite2D:texture",Animation.TYPE_VALUE)
		if track >= 0:
			for i in clip.track_get_key_count(track):
				var source := clip.track_get_key_value(track,i) as AtlasTexture
				if source == null: continue
				var sheet := source.atlas.resource_path.get_file()
				if not FITTED_SHEETS.has(sheet): continue
				var frame := source.duplicate(false) as AtlasTexture
				frame.atlas = FITTED_SHEETS[sheet][0]
				outfit_frames[frame] = FITTED_SHEETS[sheet]
				clip.track_set_key_value(track,i,frame)
		result.add_animation(key,clip)
	return result

func _sync_outfit() -> void:
	if fitted == (not player_controller.story_limited): return
	fitted = not player_controller.story_limited
	outfit_frames.clear()
	far_side = false
	pose.texture = FITTED_MOTION[0] if fitted else original_motion
	animation_player.remove_animation_library("")
	animation_player.add_animation_library("",_fitted_library() if fitted else original_library)
	active_animation = &""
	sprite.texture = animation_player.get_animation("idle").track_get_key_value(0,0)

# The right shin is on the far side when facing left. Keep playback and climb time intact.
func _update_side() -> void:
	if not fitted or far_side == sprite.flip_h: return
	far_side = sprite.flip_h
	var side := int(far_side)
	for frame in outfit_frames:
		frame.atlas = outfit_frames[frame][side]
	pose.texture = FITTED_MOTION[side]

func _physics_process(delta: float) -> void:
	if dust_time > 0.0:
		dust_time = maxf(0.0,dust_time-delta)
		var remaining := dust_time / DUST_DURATION
		dust.frame = mini(4,int((1.0-remaining)*5))
		dust.modulate.a = remaining * (0.50 if hard_landing else 0.30)
		dust.visible = dust_time > 0.0
	if player_controller.is_on_floor() and not player_controller.cinematic_locked:
		var speed := absf(player_controller.velocity.x)
		if speed > 8.0 and not player_controller.is_dashing:
			foot_distance += speed * delta
			var stride := 39.0 if speed > 120 else 28.0
			if foot_distance >= stride:
				foot_distance -= stride
				Global.audio.cue("step", -13.0, 0.86 if player_controller.story_limited else 1.0)
		else:
			foot_distance = 0.0
		if speed > player_controller.speed * 1.1:
			step_travel = fposmod(step_travel + speed * delta, RUN_STRIDE)
		elif speed < 12.0:
			step_travel = 0.0

func _process(delta: float) -> void:
	_sync_outfit()
	var velocity := player_controller.velocity
	var wall_normal := player_controller.wall_normal
	var touching_wall = player_controller.wall_attached
	if player_controller.is_dashing:
		if not is_zero_approx(player_controller.dash_direction.x):
			sprite.flip_h = player_controller.dash_direction.x < 0
	elif player_controller.is_attacking:
		sprite.flip_h = player_controller.attack_direction < 0
	elif is_instance_valid(player_controller.grapple.anchor):
		sprite.flip_h = player_controller.grapple.port_side < 0.0
	elif touching_wall:
		sprite.flip_h = wall_normal.x > 0
	elif player_controller.wall_jump_lock > 0.0 and absf(player_controller.velocity.x) > 0.1:
		sprite.flip_h = player_controller.velocity.x < 0.0
	elif player_controller.is_on_floor() and velocity.x * player_controller.direction < -8.0:
		sprite.flip_h = velocity.x < 0.0
	elif player_controller.direction != 0:
		sprite.flip_h = player_controller.direction < 0

	_update_side()
	# Select one state per frame so airborne/wall animations keep advancing.
	var next_animation: StringName = &"idle"
	if player_controller.is_dashing:
		next_animation = &"dash"
	elif player_controller.is_attacking:
		next_animation = player_controller.attack_animation
	elif touching_wall:
		next_animation = &"wall_climb"
	elif player_controller.is_on_floor() and player_controller.get_floor_normal().dot(player_controller.up_direction) < 0.999 and absf(player_controller.velocity.x) > 0.1:
		next_animation = &"move"
	elif not player_controller.is_on_floor():
		if player_controller.velocity.y < 0:
			next_animation = &"jump"
		else:
			next_animation = &"fall"
	elif absf(player_controller.velocity.x) > player_controller.speed * 1.1:
		next_animation = &"run"
	elif abs(player_controller.velocity.x) > 0:
		next_animation = &"move"
	if player_controller.story_limited and next_animation == &"move":
		next_animation = &"limp"
	# Reverse the same timeline on descent; pause in place when W/S are released.
	if next_animation == &"wall_climb":
		animation_player.speed_scale = -signf(player_controller.velocity.y) if absf(player_controller.velocity.y) > 0.1 else 0.0
	elif player_controller.is_attacking:
		animation_player.speed_scale = animation_player.get_animation(next_animation).length / (0.32 if player_controller.firing else player_controller.attack_duration)
	elif next_animation == &"dash":
		animation_player.speed_scale = animation_player.get_animation(&"dash").length / player_controller.dash_duration
	else:
		animation_player.speed_scale = 1.0
	# Keep the foot anchor consistent across the sprite sheets.
	sprite.position = base_sprite_position
	if next_animation == &"wall_climb":
		sprite.position.x -= wall_normal.x
	if active_animation != next_animation:
		if active_animation == &"wall_climb":
			climb_position = animation_player.current_animation_position
		active_animation = next_animation
		animation_player.play(next_animation, 0.0)
		if next_animation == &"wall_climb":
			animation_player.seek(climb_position, true)
		animation_player.advance(0.0)
	if not touching_wall:
		climb_position = 0.0
	_update_motion_pose(delta)
	if player_controller.interaction_hold > 0.0:
		# A brief lean into the desk. Keep the planted foot fixed.
		var turn := -1.0 if sprite.flip_h else 1.0
		var amount := sin(PI*clampf(player_controller.interaction_hold/0.23,0,1))
		sprite.rotation = turn*0.12*amount
		sprite.position.x += turn*roundf(2.5*amount)
	else:
		sprite.rotation = 0.0
	if player_controller.firing:
		sprite.position.x -= signf(player_controller.attack_direction) * maxf(0,2-absf(player_controller.attack_timer-0.1)*24)
	modulate = Color("ebaa92") if player_controller.hurt_time > 0.55 and not Global.reduced_flash else Color.WHITE
	if player_controller.hurt_time > 0.68 and not player_controller.is_dashing and not player_controller.is_attacking:
		pose.visible = true
		sprite.hide()
		pose.position = base_sprite_position
		pose.frame = 12 if player_controller.hurt_time>0.76 else 13
		pose.flip_h = sprite.flip_h
	if player_controller.defeated:
		pose.flip_h = sprite.flip_h
		pose.visible = true
		sprite.hide()
		pose.frame = 16
		pose.position = base_sprite_position

func _update_motion_pose(delta: float) -> void:
	landing_time = maxf(0.0, landing_time - delta)
	var frame := -1
	if not player_controller.story_limited and not player_controller.is_attacking and not player_controller.cinematic_locked:
		frame = _motion_frame()
	pose.visible = frame >= 0
	sprite.visible = not pose.visible
	if pose.visible:
		pose.frame = frame
		pose.flip_h = sprite.flip_h
		pose.position = sprite.position

func _motion_frame() -> int:
	var hero := player_controller
	var velocity := hero.velocity
	var speed := absf(velocity.x)
	if hero.is_dashing:
		if hero.dash_timer >= hero.dash_duration - 0.035:
			return 18
		return 8 if hero.dash_timer > 0.052 else 9
	if is_instance_valid(hero.grapple.anchor):
		if hero.grapple.catch_flash > 0.08:
			return 10
		return 19 if speed > 220.0 else 11
	if hero.wall_attached:
		return -1 if hero.wall_climb else 7
	if not hero.is_on_floor():
		if hero.wall_jump_lock > 0.03:
			return 17
		if hero.grapple.release_flash > 0.0 or hero.dash_recovery > 0.035:
			return 20
		if velocity.y < -220.0:
			return 3
		return 5 if velocity.y > 105.0 else 4
	if landing_time > 0.0:
		return 16 if hard_landing and landing_time > 0.055 else 15
	if velocity.x * hero.direction < -8.0:
		return 12 if speed > 34.0 else 13
	if hero.direction == 0.0 and speed > 5.0:
		return 1 if speed > 38.0 else 14
	if hero.direction != 0.0 and speed > 3.0 and speed < 48.0:
		return 0 if speed < 24.0 else 13
	if active_animation == &"run":
		return RUN_FIRST_FRAME + floori(step_travel / RUN_STRIDE * RUN_FRAMES)
	return -1

func _ready() -> void:
	dust.name = "LandingDust"
	dust.texture = DUST
	dust.hframes = 5
	dust.texture_filter = TEXTURE_FILTER_NEAREST
	dust.top_level = true
	dust.hide()
	add_child(dust)
	player_controller.landed.connect(_landing_effect)
	player_controller.dash_started.connect(_dash_effect)
	player_controller.jumped.connect(_on_takeoff)
	if player_controller.story_limited:
		var library := animation_player.get_animation_library("").duplicate(true) as AnimationLibrary
		animation_player.remove_animation_library("")
		animation_player.add_animation_library("", library)
		var limp := library.get_animation("move").duplicate(true) as Animation
		limp.resource_name = "limp"
		limp.length = 0.92
		var times := [0.0, 0.24, 0.36, 0.48, 0.60, 0.80]
		var frames: Array = []
		for i in limp.track_get_key_count(0):
			frames.append(limp.track_get_key_value(0, i))
		for i in range(limp.track_get_key_count(0) - 1, -1, -1):
			limp.track_remove_key(0, i)
		for i in mini(times.size(), frames.size()):
			limp.track_insert_key(0, times[i], frames[i])
		library.add_animation("limp", limp)
		original_library = library
	_sync_outfit()

func _landing_effect(speed: float) -> void:
	if dust_time > 0.0: return
	hard_landing = speed > 235.0
	if speed > 125.0:
		Global.audio.cue("step", -6.0, 0.68)
	landing_time = 0.105 if hard_landing else (0.052 if speed > 65.0 else 0.0)
	step_travel = 0.0
	if speed < 165.0 or player_controller.cinematic_locked or player_controller.is_dashing:
		return
	# A single world-space puff at the sole, never the collectible flash.
	dust_time = DUST_DURATION
	dust.global_position = (player_controller.global_position + Vector2(0,5)).round()
	dust.reset_physics_interpolation()
	dust.frame = 0
	dust.modulate.a = 0.50 if hard_landing else 0.30
	dust.show()

func _on_takeoff(from_wall: bool) -> void:
	Global.audio.cue("spring", -12.0, 1.35 if from_wall else 0.88)
	landing_time = 0.0

func _dash_effect(heading: Vector2) -> void:
	Global.audio.cue("thrust", -6.0)
	IMPACT.dash_wake(player_controller.get_parent(), player_controller.global_position - Vector2(0, 9), heading)
