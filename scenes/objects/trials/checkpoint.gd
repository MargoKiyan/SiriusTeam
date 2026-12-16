@tool
extends Area2D

var active := false

func set_active(value: bool) -> void:
	active = value
	queue_redraw()

func _draw() -> void:
	var texture := preload("res://assets/art/environment16/devices/relay.png")
	draw_texture_rect_region(texture,Rect2(-8,-32,16,32),Rect2(48 if active else 16,0,16,32))
