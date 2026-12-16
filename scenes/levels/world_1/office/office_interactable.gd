extends Area2D
signal used(id: String)
signal proximity_changed
@export var interaction_id := ""
@export var prompt := "Inspect"
var nearby_player: Node2D
var available := true

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_entered)
	body_exited.connect(_exited)

func _entered(body: Node2D) -> void:
	if body.is_in_group("main_player"):
		nearby_player = body
		proximity_changed.emit()

func _exited(body: Node2D) -> void:
	if body == nearby_player:
		nearby_player = null
		proximity_changed.emit()

func activate() -> bool:
	if not available or not is_instance_valid(nearby_player): return false
	if not overlaps_body(nearby_player): return false
	used.emit(interaction_id)
	return true
