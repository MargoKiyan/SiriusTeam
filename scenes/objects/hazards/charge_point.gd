extends Area2D
class_name ChargePoint

@onready var sprite: Sprite2D = $Sprite2D
var is_open: bool = false

func _ready() -> void:
	add_to_group("charge_points")
	close()

func open() -> void:
	is_open = true
	sprite.region_rect.position.x = 22

func close() -> void:
	is_open = false
	sprite.region_rect.position.x = 0

func _on_body_entered(body) -> void:
	if body is PlatformerHeroController:
		open()
		Global.able_charge = true
		Global.charge_point = self

func _on_body_exited(body) -> void:
	if body is PlatformerHeroController:
		close()
		if Global.charge_point == self:
			Global.able_charge = false
			Global.charge_point = null
			for point in get_tree().get_nodes_in_group("charge_points"):
				if point != self and point.get_overlapping_bodies().has(body):
					Global.charge_point = point
					Global.able_charge = true
					break
