extends Node2D

@onready var exit: AreaExit = $AreaExit

func _ready() -> void:
	Global.energy_cells_changed.connect(_update_exit)
	_update_exit(Global.energy_cells)

func _update_exit(count: int) -> void:
	if count >= Global.REQUIRED_ENERGY_CELLS:
		exit.open()
	else:
		exit.close()
