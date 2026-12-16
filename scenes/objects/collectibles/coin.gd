extends Area2D

var collected = false

func _on_body_entered(body) -> void:
	if body is PlatformerHeroController and not collected:
		collected = true
		Global.add_energy_cell()
		queue_free()
