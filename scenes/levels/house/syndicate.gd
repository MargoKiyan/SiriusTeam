extends Area2D

const FX = preload("res://scenes/objects/trials/impact.gd")
const NAMES := ["Collector","Lookout","Piston runner","House guard","The Director"]
const Pixels = preload("res://scenes/objects/trials/pixel_fx.gd")
const ROOT := "res://assets/art/environment16/motion/"
const SHEETS := [
	preload(ROOT+"collector.png"), preload(ROOT+"lookout.png"),
	preload(ROOT+"runner.png"), preload(ROOT+"guard.png"), preload(ROOT+"director.png")
]
const HEALTH := [3,3,4,4,9]
enum { CLOSE, SHOT, RAM, SHIELD, CHIEF }
var role: int
var room
var actor: PlatformerHeroController
var hp: int
var mode := "hunt"
var seconds := 0.6
var elapsed := 0.0
var stagger := 0.0
var face := -1.0
var aim := Vector2.LEFT
var pattern := ""
var last_move := ""
var skin := Sprite2D.new()
var animation := ""
var reel := 0.0
var dash_hits := false
var phase: int:
	get: return 1 if role != CHIEF else clampi(1 + floori((9-hp)/3.0),1,3)

func _ready() -> void:
	room = get_parent()
	actor = room.player
	hp = HEALTH[role]
	collision_layer = 5
	collision_mask = 0
	var box := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(26,38) if role == CHIEF else Vector2(16,32)
	box.shape = shape
	add_child(box)
	add_child(skin)
	skin.texture = SHEETS[role]
	skin.hframes = 6
	skin.vframes = 6
	skin.position.y = -16 if role == CHIEF else -8
	skin.texture_filter = TEXTURE_FILTER_NEAREST
	skin.show_behind_parent = true
	_play("Idle")

func _play(action: String) -> void:
	if action != animation:
		animation = action
		reel = 0.0
	skin.flip_h = face < 0
	var step := clampi(int(_progress()*6),0,5)
	var frame := int(reel*7)%6
	if role == CHIEF:
		skin.modulate = [Color.WHITE,Color("ffcea4"),Color("ff9682")][phase-1] if armoured() else Color("a9f3ea")
	if hp <= 0:
		frame = 30 + mini(5,int(reel*10))
	elif stagger > 0:
		frame = 24 + clampi(int((1.0-stagger/0.17)*6),0,5)
	elif mode == "warn":
		if role != CHIEF:
			frame = 12 + step
		elif pattern == "quake":
			frame = 18 + mini(3,int(_progress()*4))
		else:
			frame = 6 + step
	elif mode == "strike":
		if role != CHIEF:
			frame = 18 + step
		elif pattern == "quake":
			frame = 22 if step == 0 else 23
		else:
			frame = 12 + step
	elif mode == "open":
		if role == CHIEF and pattern == "quake":
			frame = [23,22,19,18,6,0][mini(5,int(elapsed*13))]
		elif pattern == "rush":
			frame = (6 if role == CHIEF else 12) + maxi(0,5-int(elapsed*16))
		elif elapsed < 0.1:
			frame = 23
	elif action == "Walk":
		frame = 6 + int(reel*12)%6
	skin.frame = frame

func _progress() -> float:
	return clampf(elapsed/maxf(0.01,elapsed+seconds),0,1)

func _state(next: String, duration: float) -> void:
	mode = next
	seconds = duration
	elapsed = 0

func _physics_process(delta: float) -> void:
	reel += delta
	queue_redraw()
	if hp <= 0:
		_play("Dead")
		return
	if actor.cinematic_locked: return
	elapsed += delta
	seconds -= delta
	stagger = maxf(0,stagger-delta)
	var gap := actor.position-Vector2(0,8)-position
	if not actor.is_dashing: dash_hits = false
	if actor.is_dashing and not dash_hits and gap.length() < 23:
		dash_hits = true
		take_hit("dash")
		if hp <= 0: return
	var pose := "Idle"
	match mode:
		"hunt":
			if absf(gap.x) > 1: face = signf(gap.x)
			if role in [CLOSE,SHIELD] and absf(gap.x)>26:
				position.x += face*delta*(64 if role == CLOSE else 82)
				pose = "Walk"
			elif seconds <= 0:
				pattern = ["hook","bolt","rush","hook","rush"][role]
				if role == CHIEF:
					if phase == 2 or (phase == 3 and last_move == "rush"): pattern = "quake"
				last_move = pattern
				aim = gap.normalized() if gap.length() > 0 else Vector2(face,0)
				_state("warn",0.76 if phase < 3 else 0.56)
				Global.audio.spatial(self,"alert",0.8 if pattern == "quake" else 1.16)
		"warn":
			if seconds <= 0:
				_state("strike",0.48 if pattern=="rush" else 0.23)
				if pattern == "bolt": room.fire(position,aim,false)
				else: Global.audio.spatial(self,"thrust",0.7)
				if pattern == "quake": room.impact(position+Vector2(0,15))
		"strike":
			pose = "Shot" if pattern == "bolt" else ("Attack" if role in [RAM,CHIEF] else "Attack_1")
			match pattern:
				"hook":
					if absf(gap.x)<42 and absf(gap.y)<27 and gap.x*face >= -6: room.hurt()
				"rush":
					position.x = clampf(position.x+face*delta*490,28,392)
					if absf(gap.x)<24 and absf(gap.y)<26: room.hurt()
				"quake":
					if actor.position.y>125: room.hurt()
			if seconds <= 0: _state("open",1.24 if phase < 3 else 0.94)
		"open":
			if seconds <= 0: _state("hunt",0.32)
	_play("Hurt" if stagger>0 else pose)

func armoured() -> bool:
	return role in [SHIELD,CHIEF] and mode != "open" or role == RAM and mode in ["warn","strike"]

func take_hit(kind := "melee") -> void:
	if hp <= 0 or stagger > 0 or actor.cinematic_locked: return
	if armoured() and not (kind=="dash" and role==SHIELD):
		FX.burst(room,position,Color("90c8ed"))
		Global.audio.spatial(self,"ratchet",1.35)
		return
	hp = maxi(0,hp-(1 if kind=="pulse" else 2))
	stagger = 0.17
	room.impact(position)
	if role == CLOSE and mode=="warn": _state("open",0.44)
	if hp == 0:
		set_deferred("collision_layer",0)
		_state("dead",0)
		room.defeat()

func hint() -> String:
	if mode=="dead": return "Down"
	if mode=="open": return "EXPOSED   /   Counter now"
	if mode in ["warn","strike"]:
		return {"hook":"HOOK   /   Step back","bolt":"PULSE   /   Jump","rush":"RUSH   /   Dash through","quake":"FLOOR SURGE   /   Jump or grapple"}[pattern]
	return "Guard up" if armoured() else "Closing in" if role==CLOSE else "Tracking"

func _draw() -> void:
	if not hp: return
	if role == CHIEF:
		for i in phase:
			draw_texture_rect_region(preload("res://assets/art/environment16/devices/relay.png"),Rect2(-10+i*7,-46,7,7),Rect2(3 if armoured() else 51,0,7,7))
	if armoured():
		draw_set_transform(Vector2.ZERO,0,Vector2(face,1))
		draw_texture(Pixels.SHIELD,Vector2(12,-22))
		draw_set_transform(Vector2.ZERO)
	if mode not in ["warn","strike"]: return
	var ink := Color("ffce81") if mode=="warn" else Color("ff7664")
	if pattern == "quake":
		var origin := Vector2(-position.x,16)
		if mode == "warn":
			Pixels.strip(self,Pixels.MARK,origin-Vector2(0,4),origin+Vector2(420,-4),ink)
		else:
			Pixels.band(self,Pixels.QUAKE[mini(3,int(_progress()*4))],origin,420)
	else:
		var end := aim*410 if pattern=="bolt" else Vector2((235 if pattern=="rush" else 42)*face,0)
		Pixels.strip(self,Pixels.ARROWS,Vector2.ZERO,end,Color(ink,0.72))
	Pixels.timer(self,Vector2(0,-56 if role==CHIEF else -33),_progress(),ink)
