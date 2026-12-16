@tool
extends Area2D

signal sprung

@export var launch_speed := 460.0
var pressed_for := 0.0

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if pressed_for > 0.0:
		pressed_for = maxf(0.0, pressed_for - delta)
		queue_redraw()
	for body in get_overlapping_bodies():
		if body is PlatformerHeroController and body.is_on_floor() and not body.is_attacking and not body.is_dashing:
			if pressed_for <= 0.0:
				body.launch_upward(launch_speed)
				pressed_for = 0.19
				sprung.emit()
				queue_redraw()

func _draw() -> void:
	var frame := clampi(1+int((0.19-pressed_for)*15),1,3) if pressed_for>0 else 0
	draw_texture_rect_region(preload("res://assets/art/environment16/devices/spring.png"),Rect2(-12,-20,24,20),Rect2(24*frame,0,24,20))
