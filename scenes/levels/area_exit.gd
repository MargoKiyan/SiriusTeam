extends Area2D
class_name AreaExit

@onready var sprite: Sprite2D = $Sprite2D
var is_open: bool = false
var transitioning = false

func _ready() -> void:
	close()

func open() -> void:
	is_open = true
	sprite.region_rect.position.x = 22

func close() -> void:
	is_open = false
	sprite.region_rect.position.x = 0

func _on_body_entered(body) -> void:
	if is_open and not transitioning and body is PlatformerHeroController:
		var scene = get_tree().current_scene
		if scene != null and scene.has_method("next_level"):
			transitioning = true
			scene.call_deferred("next_level")
