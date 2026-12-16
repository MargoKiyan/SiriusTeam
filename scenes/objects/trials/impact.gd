extends Node2D

var tint: Color
var time := 0.0
var spread: float
var heading := Vector2.ZERO

static func burst(parent: Node, point: Vector2, color: Color, strength: float = 1.0) -> void:
	_spawn(parent, point, color, strength, Vector2.ZERO)

static func dash_wake(parent: Node, point: Vector2, aim: Vector2) -> void:
	_spawn(parent, point, Color("9dd7bb"), 1.0, aim)

static func _spawn(parent: Node, point: Vector2, color: Color, strength: float, aim: Vector2) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var art := parent.get_node_or_null("Environment16/Instruments")
	if art:
		var tex: Texture2D = art.WAKE if not aim.is_zero_approx() else art.PICKUP
		if parent.get("respawn_pending") == true: tex = art.BURST
		art.effect(tex,point,aim)
		return
	var effect := new()
	effect.tint = Color(color, color.a * (0.32 if Global.reduced_flash else 1.0))
	effect.spread = strength
	effect.heading = aim
	effect.z_index = 4 if aim.is_zero_approx() else 2
	parent.add_child(effect)
	effect.global_position = point
	effect.reset_physics_interpolation()

func _process(delta: float) -> void:
	time += delta
	if time >= 0.22:
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	var texture := preload("res://assets/art/environment16/devices/pickup.png") if heading.is_zero_approx() else preload("res://assets/art/environment16/devices/wake.png")
	var size := texture.get_size()/Vector2(3,1)
	draw_set_transform(-heading*time*54,heading.angle(),Vector2.ONE*spread)
	draw_texture_rect_region(texture,Rect2(-size*0.5,size),Rect2(size.x*mini(2,int(time*14)),0,size.x,size.y),tint)
