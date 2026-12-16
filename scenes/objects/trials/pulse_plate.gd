@tool
extends Area2D

signal shocked(body: CharacterBody2D)

const Pixels = preload("res://scenes/objects/trials/pixel_fx.gd")
enum Phase {SAFE, WARNING, LIVE}

const SAFE_TIME := 2.45
const WARNING_TIME := 0.87
const LIVE_TIME := 0.78
const PERIOD := SAFE_TIME + WARNING_TIME + LIVE_TIME

@export var width := 56.0
@export_range(0.0, 4.2, 0.05) var phase_offset := 0.0
var elapsed := 0.0
var phase := Phase.SAFE

func _ready() -> void:
	elapsed = phase_offset

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	elapsed = fposmod(elapsed + delta, PERIOD)
	if elapsed >= SAFE_TIME + WARNING_TIME:
		phase = Phase.LIVE
	elif elapsed >= SAFE_TIME:
		phase = Phase.WARNING
	else:
		phase = Phase.SAFE
	queue_redraw()
	if phase == Phase.LIVE:
		for body in get_overlapping_bodies():
			if body is PlatformerHeroController:
				shocked.emit(body)

func _draw() -> void:
	var left := -width * 0.5
	var tint: Color = [Color("79d8c8"),Color("f7c078"),Color("ff7970")][phase]
	if phase == Phase.WARNING:
		Pixels.strip(self,Pixels.MARK,Vector2(left,-19),Vector2(-left,-19),tint)
	elif phase == Phase.LIVE:
		var step := int(elapsed*14)%4
		Pixels.band(self,Pixels.LIVE[step],Vector2(left,0),width)
		Pixels.strip(self,Pixels.SPARK,Vector2(left,-20),Vector2(-left,-20),tint)
	for x in range(0,ceili(width),16):
		var w := minf(16,width-x)
		draw_texture_rect_region(preload("res://assets/art/environment16/atlases/masonry.png"),Rect2(left+x,-5,w,5),Rect2(0,208,w,5))
	for x in [left,-left-12]:
		draw_texture(preload("res://assets/art/environment16/campaign/props/isolator.png"),Vector2(x,-20),tint)
	# The three lamps count down the safe window and stay solid red while energized.
	var lamps := ceili((SAFE_TIME - elapsed) * 3.0 / SAFE_TIME) if phase == Phase.SAFE else 3
	for index in 3:
		draw_texture_rect_region(Pixels.LAMP,Rect2(-9+index*6,-10,6,6),Rect2(51,0,7,7),tint if index < lamps else Color("364452"))
