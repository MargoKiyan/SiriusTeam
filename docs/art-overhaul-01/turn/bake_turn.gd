extends SceneTree
# Run from the project root using godot --headless --script <path>.
const ROOT := "res://assets/game_assets/main_character/"
const TARGET := ROOT+"fitted/"
var ref := preload("res://assets/game_assets/main_character/fitted/gg.png").get_image()

# Each pose records the brass socket and the centre of the foot in local pixels.
# Sample the actual socket, piston and sole from gg, keeping the outline of each pose.
func leg(img: Image, origin: Vector2i, path: Vector4i) -> void:
	var centers := [12,12,12,12,11,11,11,10,10,10,10,10,10]
	for y in range(path.y,path.w+1):
		var t := float(y-path.y)/(path.w-path.y)
		var src := roundi(t*12)
		var mid := roundi(lerpf(path.x,path.z,t))
		for dx in range(-4,5):
			var at := origin+Vector2i(mid+dx,y)
			var original := img.get_pixelv(at)
			if original.a < 0.5: continue
			var sample := ref.get_pixel(centers[src]+dx,35+src)
			if sample.a > 0.5:
				img.set_pixelv(at,sample.darkened(0.13))
			elif abs(dx)<=3 and original.b >= original.r:
				img.set_pixelv(at,ref.get_pixel(10,47))

func row(img: Image, y: int, step: int, keys: Array) -> void:
	for i in keys.size():
		var p: Array = keys[i]
		leg(img,Vector2i(i*step,y),Vector4i(p[0],p[1],p[2],p[3]))

func save(img: Image, file: String) -> void:
	assert(img.save_png(TARGET+file+".png")==OK)

func _initialize() -> void:
	var main: Image = load(ROOT+"ggmain.png").get_image()
	var walk: Image = load(ROOT+"walking/walk-sheet.png").get_image()
	var strike: Image = load(ROOT+"fight/fight-sheet.png").get_image()
	var motion: Image = load("res://assets/sprites/main_player/prosthesis_motion.png").get_image()
	for img in [main,walk,strike,motion]: img.convert(Image.FORMAT_RGBA8)
	# Opposite-facing frames are sampled BEFORE the existing flip_h.
	# Always start with the unmodified legs so the near shin stays natural.
	row(main,27,32,[[19,35,19,46],[19,35,19,46],[19,35,19,46],[19,35,19,46]])
	for i in 4:
		main.fill_rect(Rect2i(i*32+22,27+43,5,5),Color.TRANSPARENT)
	row(walk,0,32,[[19,36,19,47],[18,37,15,46],[15,37,14,44],[14,37,13,44],[15,37,14,43],[20,35,20,44]])
	row(main,327,32,[[19,35,19,46],[20,35,19,46],[20,35,19,46],[19,33,18,44],[19,32,16,42],[21,35,18,46]])
	row(main,427,32,[[23,31,23,42],[22,32,22,43],[22,34,22,44],[22,35,21,44],[22,36,22,44],[21,35,21,44],[21,34,20,43],[21,32,20,41],[22,31,21,42]])
	row(main,227,48,[[28,35,30,45],[28,36,29,47],[26,36,27,47],[29,34,28,40],[20,35,17,47],[20,35,16,47],[21,36,16,44],[21,36,17,44],[22,35,21,43]])
	var punches := [[30,36,30,46],[30,36,30,46],[30,36,30,46],[32,36,32,46],[32,36,32,46],[30,36,30,46]]
	row(main,527,48,punches)
	row(strike,0,48,punches)
	# The secondary sheet has separate keyed poses for acceleration, grapple, landings and run.
	# Restore dark trousers on the far leg before fitting the articulated leg.
	for y in motion.get_height():
		for x in motion.get_width():
			var c := motion.get_pixel(x,y)
			if c==Color("506365"): motion.set_pixel(x,y,Color("282a32"))
			if c==Color("c89a5e") and y%52>=33: motion.set_pixel(x,y,Color("483d37"))
	row(motion,0,48,[[31,39,33,49],[32,38,35,49],[28,39,29,49],[31,34,31,42],[31,34,31,43],[28,37,30,49],[29,40,32,49],[32,32,33,39],[11,39,11,45],[26,36,26,47]])
	row(motion,52,48,[[29,36,28,46],[27,38,24,48],[32,38,35,49],[29,38,30,49],[28,39,30,49],[29,40,32,49],[31,41,32,49],[26,36,26,44],[26,37,25,48],[13,36,12,43]])
	row(motion,104,48,[[32,37,35,44],[30,38,31,49],[26,38,28,49],[27,36,28,42],[19,37,16,47],[15,37,14,45],[19,38,19,45],[29,35,29,41],[31,37,34,44]])
	save(main,"hero_far")
	save(walk,"walk_far")
	save(strike,"strike_far")
	save(motion,"motion_far")
	var dust := Image.create(100,6,false,Image.FORMAT_RGBA8)
	var cells := [
		["","","","","       .+++.","     .+xxxx++. "],
		["","","","     .+    .","    .++..  ++.","   .+xxx++++xx+."],
		["","","    .        .","   .++     .++.","  .+++.   .++++."," .+xx++...++xx++."],
		["","   .          .","  .+.        .+."," .++..      .+++."," .+x+.      .+xx+."," .++..       .+++."],
		["  ."," ..           . ."," .+.           .+."," ..            .++.",". .             . .",""]
	]
	for i in cells.size():
		for y in 6:
			var line: String = cells[i][y]
			for x in line.length():
				var ink := " .+x".find(line[x])
				dust.set_pixel(i*20+x,y,[Color.TRANSPARENT,Color("a99d9177"),Color("94887cba"),Color("7d726aff")][ink])
	save(dust,"dust")
	quit()
