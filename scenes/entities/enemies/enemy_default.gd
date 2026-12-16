extends Area2D

var defeated = false

func take_hit() -> void:
	if defeated:
		return
	defeated = true
	get_parent().queue_free()
	Global.add_energy_cell()

func _on_body_entered(body) -> void:
	if body is PlatformerHeroController and body.is_dashing:
		take_hit()
