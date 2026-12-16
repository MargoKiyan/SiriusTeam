extends Node2D

signal crushed(actor: CharacterBody2D)
signal slammed

enum Phase { OPEN, WARNING, STROKE, RETURN }
const OPEN_TIME := 1.55
const WARNING_TIME := 0.70
const STROKE_TIME := 0.50
const RETURN_TIME := 0.32
const PERIOD := OPEN_TIME + WARNING_TIME + STROKE_TIME + RETURN_TIME
const HEAD_HEIGHT := 14.0
const PARKED := -80.0

var width := 48.0
var elapsed := 0.0
var phase := Phase.OPEN
var head_top := PARKED
var query := PhysicsShapeQueryParameters2D.new()

func _ready() -> void:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width - 4.0, HEAD_HEIGHT)
	query.shape = shape
	query.collision_mask = 1
	query.collide_with_areas = false

func _physics_process(delta: float) -> void:
	var previous_top := head_top
	elapsed = fposmod(elapsed + delta, PERIOD)
	var phase_time := elapsed - OPEN_TIME
	if phase_time < 0.0:
		phase = Phase.OPEN
		head_top = PARKED
	elif phase_time < WARNING_TIME:
		phase = Phase.WARNING
		head_top = PARKED + 4.0 * phase_time / WARNING_TIME
	elif phase_time < WARNING_TIME + STROKE_TIME:
		phase = Phase.STROKE
		head_top = lerpf(PARKED + 4.0, -HEAD_HEIGHT, clampf((phase_time - WARNING_TIME) / 0.14, 0.0, 1.0))
		if previous_top < -HEAD_HEIGHT - 0.2 and head_top >= -HEAD_HEIGHT:
			slammed.emit()
	else:
		phase = Phase.RETURN
		head_top = lerpf(-HEAD_HEIGHT, PARKED, (phase_time - WARNING_TIME - STROKE_TIME) / RETURN_TIME)
	queue_redraw()
	query.transform = Transform2D(0.0, global_position + Vector2(0, head_top + HEAD_HEIGHT * 0.5))
	for hit in get_world_2d().direct_space_state.intersect_shape(query, 4):
		if hit.collider is PlatformerHeroController:
			crushed.emit(hit.collider)

const Pixels = preload("res://scenes/objects/trials/pixel_fx.gd")

func _draw() -> void:
	var left := -width * 0.5
	var light := Color("91ccb3")
	if phase == Phase.WARNING:
		light = Color("f2bd6b")
		for x in [left + 2.0, -left - 3.0]:
			Pixels.strip(self,Pixels.ARROWS,Vector2(x,-60),Vector2(x,-2),Color("f2bd6ba0"))
		var countdown := clampf((elapsed - OPEN_TIME) / WARNING_TIME, 0.0, 1.0)
		Pixels.strip(self,Pixels.BRAID,Vector2(left+4,-4),Vector2(left+4+(width-8)*countdown,-4),light)
	elif phase == Phase.STROKE or phase == Phase.RETURN:
		light = Color("ef836b")
	var metal := preload("res://assets/art/environment16/atlases/masonry.png")
	for y in range(-111,ceili(head_top),16):
		var h := minf(16,head_top-y)
		draw_texture_rect_region(metal,Rect2(-8,y,16,h),Rect2(0,96,16,h))
	draw_texture(preload("res://assets/art/environment16/campaign/props/piston.png"),Vector2(-16,-130))
	for x in range(0,int(width)-4,32):
		var w := minf(32,width-4-x)
		draw_texture_rect_region(preload("res://assets/art/environment16/campaign/ram.png"),Rect2(left+2+x,head_top,w,12),Rect2(0,0,w,12))
	Pixels.strip(self,Pixels.BRAID,Vector2(left+2,head_top+12),Vector2(-left-2,head_top+12),light)
