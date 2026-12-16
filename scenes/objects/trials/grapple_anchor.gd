@tool
extends Node2D

var highlighted := false:
	set(value):
		highlighted = value
		queue_redraw()

func _ready() -> void:
	add_to_group("grapple_anchor")

func _draw() -> void:
	draw_texture(preload("res://assets/art/environment16/campaign/ring.png"),Vector2(-8,-8))
	draw_texture_rect_region(preload("res://assets/art/environment16/devices/relay.png"),Rect2(-3,-3,7,7),Rect2(51 if highlighted else 19,0,7,7))
	if highlighted:
		draw_texture(preload("res://assets/art/environment16/motion/lock.png"),Vector2(-11,-11))
