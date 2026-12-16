extends Camera2D
class_name PlatformerFollowCamera

@onready var actor := get_parent() as CharacterBody2D

var lead := Vector2.ZERO
var center_range := Vector2(-INF, INF)
var route_decks: Array[Rect2] = []
var route_anchors: Array[Vector2] = []


@onready var vignette := CanvasLayer.new()
var falloff := ShaderMaterial.new()
var focus := Vector2(0.5, 0.5)


func _ready() -> void:
	set_physics_process(false)
	vignette.name = "Vignette"
	vignette.layer = 1
	add_child(vignette)
	var overlay := ColorRect.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = -100
	falloff.shader = preload("res://scenes/entities/player/focus.gdshader")
	overlay.material = falloff
	vignette.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	vignette.visible = is_current()
	if not vignette.visible: return
	# Follow the torso gently, keeping the outer corners shaded at camera limits.
	var torso := actor.get_global_transform_with_canvas() * Vector2(0, -12)
	var target := (torso / get_viewport_rect().size).clampf(0.4, 0.6)
	focus = focus.lerp(target, 1.0 - exp(-5.0 * delta))
	falloff.set_shader_parameter("focus", focus)


func track(base_lead: Vector2, vertical_range := Vector2(-INF, INF), decks: Array[Rect2] = [], anchors: Array[Vector2] = []) -> void:
	lead = base_lead
	center_range = vertical_range
	route_decks = decks
	route_anchors = anchors
	offset = Vector2.ZERO
	position_smoothing_speed = 13.0
	set_physics_process(true)
	reset_tracking()


var recoil: Tween

func impact() -> void:
	if Global.reduced_shake: return
	if recoil:
		recoil.kill()
	offset = Vector2(-1, 1)
	recoil = create_tween()
	recoil.tween_property(self, "offset", Vector2(1, 0), 0.035)
	recoil.tween_property(self, "offset", Vector2.ZERO, 0.065)

func reset_tracking() -> void:
	if recoil:
		recoil.kill()
	offset = Vector2.ZERO
	if is_physics_processing():
		position = _target_offset()
	reset_physics_interpolation()
	reset_smoothing()
	force_update_scroll()


func _physics_process(delta: float) -> void:
	position = position.lerp(_target_offset(), 1.0 - exp(-10.0 * delta))


func _target_offset() -> Vector2:
	var look := lead
	look.x += clampf(actor.velocity.x * 0.15, -68.0, 36.0)
	if actor.velocity.x >= 0.0:
		for deck in route_decks:
			var distance := deck.position.x - actor.position.x
			if distance > 16.0:
				look.x += clampf((distance - 110.0) * 0.23, 0.0, 48.0)
				break
	look.y += clampf(actor.velocity.y * 0.085, -20.0, 18.0)
	if actor.velocity.x >= -25.0:
		for ring in route_anchors:
			var reach := ring - actor.position
			if reach.x < 45.0 or reach.x > 220.0 or reach.y > 30.0:
				continue
			look.x += clampf((reach.x - 75.0) * 0.17, 0.0, 20.0)
			look.y -= clampf((-reach.y - 70.0) * 0.20, 0.0, 20.0)
			break
	look.y = clampf(actor.position.y + look.y, center_range.x, center_range.y) - actor.position.y
	return look
