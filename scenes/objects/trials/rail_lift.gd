extends AnimatableBody2D

signal docked

enum Phase { DOCKED, DEPARTING, TRAVELLING, OFF }
const DEPARTURE_WARNING := 0.20

@export var travel := Vector2(124.0, 0.0)
@export var travel_time := 0.95
@export var dwell_time := 0.82
@export var lamp_center := 0.0
@export var starts_powered := true

@onready var home := position
var moving := false
var phase := Phase.OFF
var cycle: Tween

func _ready() -> void:
	if starts_powered:
		start_service()

func start_service() -> void:
	if cycle:
		return
	_set_phase(Phase.DOCKED)
	cycle = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_loops()
	for stop in [home + travel, home]:
		cycle.tween_interval(maxf(0.0, dwell_time - DEPARTURE_WARNING))
		cycle.tween_callback(_set_phase.bind(Phase.DEPARTING))
		cycle.tween_interval(minf(dwell_time, DEPARTURE_WARNING))
		cycle.tween_callback(_set_phase.bind(Phase.TRAVELLING))
		cycle.tween_property(self, "position", stop, travel_time).set_trans(Tween.TRANS_SINE)
		cycle.tween_callback(_arrive)

func _arrive() -> void:
	_set_phase(Phase.DOCKED)
	docked.emit()

func _set_phase(value: Phase) -> void:
	phase = value
	moving = phase == Phase.TRAVELLING
	queue_redraw()

func _draw() -> void:
	var tint := Color("46555a") if phase == Phase.OFF else Color("9cead2")
	if phase == Phase.DEPARTING or phase == Phase.TRAVELLING:
		tint = Color("eac28d")
	for x in [-23, 19]:
		draw_texture(preload("res://assets/art/environment16/campaign/props/trolley.png"),Vector2(x+lamp_center-6,5))
		draw_texture_rect_region(preload("res://assets/art/environment16/devices/relay.png"),Rect2(x+lamp_center-1,-6,7,7),Rect2([51,35,19,3][phase],0,7,7),tint)
		if phase == Phase.DEPARTING:
			draw_texture(preload("res://assets/art/environment16/motion/arrows.png"),Vector2(x+lamp_center-2,-12),tint)
