extends Node2D

var vent_time := 0.0

func _process(delta: float) -> void:
	vent_time = fposmod(vent_time + delta, 3.0)
	queue_redraw()

func _draw() -> void:
	for i in 5:
		var age := fposmod(vent_time / 3.0 + float(i) * 0.21, 1.0)
		var point := Vector2(roundf(17.0 * age + 3.0 * sin(age * TAU)), -roundf(34.0 * age))
		var vapour := preload("res://assets/art/environment16/devices/burst.png")
		draw_texture_rect_region(vapour,Rect2(point-Vector2(7,8),Vector2(14,15)),Rect2(74,0,14,15),Color(0.86,0.83,0.81,sin(age*PI)*0.45))
