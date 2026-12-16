extends AnimatableBody2D

var span := Vector2(14, 87)
var open := false

func _ready() -> void:
	collision_layer = 256
	collision_mask = 0
	set_meta(&"climbable", false)
	var shape := RectangleShape2D.new()
	shape.size = span
	var collider := CollisionShape2D.new()
	collider.shape = shape
	collider.position = span * 0.5
	add_child(collider)

func retract() -> void:
	if open:
		return
	open = true
	queue_redraw()
	var motion := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	motion.tween_property(self, "position:y", position.y - span.y - 10.0, 0.25).set_trans(Tween.TRANS_SINE)
	motion.tween_callback(queue_free)

func _draw() -> void:
	for y in range(0,ceili(span.y),16):
		for x in range(0,ceili(span.x),16):
			var w := minf(16,span.x-x)
			var h := minf(16,span.y-y)
			draw_texture_rect_region(preload("res://assets/art/environment16/atlases/masonry.png"),Rect2(x,y,w,h),Rect2(0,96,w,h))
	draw_texture_rect_region(preload("res://assets/art/environment16/devices/relay.png"),Rect2(span.x/2-3,span.y-9,7,7),Rect2(51 if open else 3,0,7,7))
