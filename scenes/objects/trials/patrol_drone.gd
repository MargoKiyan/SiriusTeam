@tool
extends Area2D

signal hit_player(body: CharacterBody2D)
signal defeated

const Pixels = preload("res://scenes/objects/trials/pixel_fx.gd")
const ROTOR := preload("res://assets/art/environment16/motion/rotor.png")
var flight := 0.0
enum State {PATROL, WARNING, CHARGING, RECOVERING}
const PATROL_SPEED := 30.0
const CHARGE_SPEED := 138.0
const WARNING_TIME := 0.80
const AMBER := Color("fdc276")
const OPEN_CORE := Color("a6e2cc")

@export var patrol_range := Vector2(-38, 54)
@export var guarded := false
@export var double_pass := false
var state := State.PATROL
var remaining := 0.0
var heading := 1.0
var destroyed := false
var shield_flash := 0.0
var second_pass := false
@onready var home := position.x
@onready var player := get_node("../Player") as PlatformerHeroController

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or destroyed or not is_instance_valid(player) or player.cinematic_locked:
		return
	flight += delta
	remaining -= delta
	shield_flash = maxf(0.0, shield_flash - delta)
	match state:
		State.PATROL:
			_move(PATROL_SPEED * delta)
			var distance := player.global_position - global_position
			var sight_range := 92.0 if guarded else 66.0
			if absf(distance.x) < sight_range and absf(distance.y) < 22 and _clear_path(player.global_position):
				heading = signf(distance.x) if absf(distance.x) > 0.1 else heading
				second_pass = false
				Global.audio.cue("alert", -8.0)
				state = State.WARNING
				remaining = WARNING_TIME
		State.WARNING:
			if remaining <= 0:
				state = State.CHARGING
				remaining = _charge_time()
		State.CHARGING:
			_move(CHARGE_SPEED * delta)
			if remaining <= 0:
				if double_pass and not second_pass:
					second_pass = true
					heading *= -1
					state = State.WARNING
					remaining = _warning_time()
				else:
					_recover()
		State.RECOVERING:
			if remaining <= 0:
				state = State.PATROL
	if overlaps_body(player) and _clear_path(player.global_position):
		if player.is_dashing and take_hit():
			return
		if state == State.CHARGING:
			hit_player.emit(player)
			_recover()
	queue_redraw()

func _charge_time() -> float:
	return 0.44 if guarded else 0.34

func _warning_time() -> float:
	return 0.55 if second_pass else WARNING_TIME

func _recover() -> void:
	state = State.RECOVERING
	remaining = _recovery_time()

func _recovery_time() -> float:
	return 1.6 if double_pass else (1.30 if guarded else 0.85)

func _clear_path(point: Vector2) -> bool:
	var ray := PhysicsRayQueryParameters2D.create(global_position, point, 256)
	return get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

func _move(distance: float) -> void:
	if not _clear_path(global_position + Vector2(heading * (distance + 10.0), 0)):
		if state == State.CHARGING:
			_recover()
		else:
			heading *= -1
		return
	position.x = clampf(position.x + distance * heading, home + patrol_range.x, home + patrol_range.y)
	if state == State.PATROL and (is_equal_approx(position.x, home + patrol_range.x) or is_equal_approx(position.x, home + patrol_range.y)):
		heading *= -1

func take_hit() -> bool:
	if destroyed or player.cinematic_locked:
		return false
	if guarded and state != State.RECOVERING:
		shield_flash = 0.13
		return false
	Global.audio.cue("contact", -3.0)
	player.get_node("Camera2D").impact()
	destroyed = true
	hide()
	Global.add_energy_cell()
	defeated.emit()
	queue_free()
	return true

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(heading, 1))
	var frame := int(flight*15)%6
	var dip := 2 if state == State.RECOVERING else 0
	if state == State.WARNING:
		var charge := clampf(1.0 - remaining / _warning_time(),0,1)
		frame = mini(5,int(charge*6))
		Pixels.timer(self,Vector2(0,-24),charge,AMBER)
		var patrol_end := home + (patrol_range.y if heading > 0.0 else patrol_range.x)
		var reach := minf(absf(patrol_end - position.x), CHARGE_SPEED * _charge_time()) + 10.0
		if reach > 12:
			Pixels.strip(self,Pixels.ARROWS,Vector2(12,7),Vector2(reach,7),AMBER)
	elif state == State.CHARGING:
		frame = clampi(int((1.0-remaining/_charge_time())*6),0,5)
	elif guarded and state == State.RECOVERING:
		Pixels.timer(self,Vector2(0,-23),remaining/_recovery_time(),OPEN_CORE)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(heading, 1))
	draw_texture_rect_region(ROTOR,Rect2(-16,-19+dip,32,32),Rect2(frame*32,int(state)*32,32,32))
	if guarded and state != State.RECOVERING:
		var opacity := 1.0 if shield_flash > 0 and not Global.reduced_flash else 0.55
		draw_texture_rect(Pixels.SHIELD,Rect2(10,-15,7,24),false,Color(1,1,1,opacity))
