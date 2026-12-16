extends Node2D

signal swing_released

const REACH := 184.0
const MIN_LENGTH := 37.0
const REEL_RATE := 125.0
const SWING_SPEED := 380.0
const REGRIP_DELAY := 0.10

var anchor: Node2D
var candidate: Node2D:
	set(value):
		if candidate == value:
			return
		if is_instance_valid(candidate):
			candidate.highlighted = false
		candidate = value
		if is_instance_valid(candidate):
			candidate.highlighted = true
var previous_anchor: Node2D
var regrip_time := 0.0
var catch_flash := 0.0
var release_flash := 0.0
var length := 0.0
var pull_length := 0.0
var carry := 0.0
var tick_origin := Vector2.ZERO
var port_side := 1.0
var aimed_side := 1.0
@onready var hero := get_parent() as CharacterBody2D

func scan(facing: float, aim: Vector2, delta_time: float) -> void:
	regrip_time = maxf(0.0, regrip_time - delta_time)
	tick_origin = global_position
	aimed_side = facing
	var origin := to_global(_port(aimed_side))
	var best := INF
	var closest: Node2D
	for node in get_tree().get_nodes_in_group("grapple_anchor"):
		if node == anchor or (node == previous_anchor and regrip_time > 0.0):
			continue
		var delta: Vector2 = node.global_position - origin
		var distance := delta.length()
		if delta.y > 14.0 or distance > REACH or distance < 12.0:
			continue
		var score := distance + (65.0 if facing * delta.x < -12.0 else 0.0)
		if not is_zero_approx(aim.y):
			score = distance + 100.0 * (1.0 - aim.dot(delta / distance))
		if score >= best:
			continue
		var ray := PhysicsRayQueryParameters2D.create(origin, node.global_position, 256, [hero.get_rid()])
		if hero.get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
			closest = node
			best = score
	candidate = closest

func attach() -> bool:
	if not is_instance_valid(candidate):
		return false
	anchor = candidate
	port_side = aimed_side
	var radial := to_global(_port(port_side)) - anchor.global_position
	length = maxf(radial.length(), MIN_LENGTH)
	pull_length = maxf(MIN_LENGTH, length - 42.0)
	hero.velocity -= radial.normalized() * 132.0
	catch_flash = 0.16
	carry = 0.0
	return true

func swing(delta: float, steer: float) -> void:
	length = move_toward(length, pull_length, REEL_RATE * delta)
	hero.velocity += Vector2(steer * 530.0, 720.0) * delta
	hero.velocity = hero.velocity.limit_length(SWING_SPEED)
	hero.move_and_slide()
	var radial := to_global(_port(port_side)) - anchor.global_position
	var distance := radial.length()
	if distance > length:
		var outward := radial / distance
		hero.move_and_collide(-outward * (distance - length))
		hero.velocity -= outward * maxf(hero.velocity.dot(outward), 0.0)

func release(keep_momentum := true) -> void:
	if is_instance_valid(anchor):
		previous_anchor = anchor
		regrip_time = REGRIP_DELAY
	if keep_momentum and is_instance_valid(anchor):
		carry = 0.30
		release_flash = 0.13
		swing_released.emit()
	else:
		carry = 0.0
	anchor = null

func _process(delta: float) -> void:
	catch_flash = maxf(0.0, catch_flash - delta)
	release_flash = maxf(0.0, release_flash - delta)
	queue_redraw()

func _port(side: float) -> Vector2:
	return Vector2(3.0 * side, -3.0)

const Pixels = preload("res://scenes/objects/trials/pixel_fx.gd")

func _draw() -> void:
	if hero.story_limited or hero.cinematic_locked:
		return
	if not is_instance_valid(anchor) and release_flash <= 0.0:
		return
	var port := _port(port_side)
	if is_instance_valid(anchor):
		var end := to_local(anchor.global_position)
		if is_physics_interpolated_and_enabled():
			# The rope is drawn with the interpolated player, but its far end stays in world space.
			var drawn_origin := tick_origin.lerp(global_position, Engine.get_physics_interpolation_fraction())
			end = to_local(anchor.global_position + global_position - drawn_origin)
		Pixels.strip(self,Pixels.BRAID,port,end,Color.WHITE if catch_flash>0 and not Global.reduced_flash else Color("b8e3d4"))
		var thread := port.lerp(end,clampf(1.0-catch_flash/0.16,0,1))
		for i in range(6,int(port.distance_to(thread)),8):
			var joint := port+port.direction_to(thread)*i
			draw_texture_rect_region(preload("res://assets/art/environment16/atlases/masonry.png"),Rect2(joint.round()-Vector2.ONE,Vector2(3,3)),Rect2(1,210,3,3))
		draw_texture(preload("res://assets/art/environment16/campaign/props/claw.png"),thread.round()-Vector2(8,5))
		if catch_flash > 0.0:
			draw_texture(Pixels.LOCK,end-Vector2(11,11),Color(1,1,1,catch_flash/0.16))
	elif release_flash > 0.0:
		Pixels.strip(self,Pixels.BRAID,port,port-hero.velocity.limit_length(220.0)*0.038,Color(1,1,1,release_flash/0.13))
