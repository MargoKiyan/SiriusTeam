extends Node2D
const FX = preload("res://scenes/objects/trials/impact.gd")
var friendly: bool
var velocity: Vector2
var lifetime := 2.4

func _physics_process(delta: float) -> void:
	lifetime -= delta
	var end := global_position + velocity*delta
	# Sweep the whole step. The enemy has a second layer just for pulses.
	var ray := PhysicsRayQueryParameters2D.create(global_position,end,260 if friendly else 257)
	ray.collide_with_areas = friendly
	ray.hit_from_inside = true
	var hit := get_world_2d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty():
		if friendly and hit.collider.has_method("take_hit"):
			hit.collider.take_hit("pulse")
		elif not friendly and hit.collider == get_parent().player:
			get_parent().hurt()
		FX.burst(self.get_parent(),hit.position,Color("ffc377"),0.6)
		queue_free()
	elif lifetime <= 0:
		queue_free()
	else:
		global_position = end

func _draw() -> void:
	var spark := preload("res://assets/art/environment16/campaign/charged.png") if friendly else preload("res://assets/art/environment16/campaign/hostile.png")
	draw_set_transform(Vector2.ZERO,velocity.angle())
	draw_texture(spark,Vector2(-14,-4))
