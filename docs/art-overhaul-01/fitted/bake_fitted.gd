extends SceneTree
# Run from the project root using godot --headless --script <path>.
const ROOT := "res://assets/game_assets/main_character/"
const TARGET := ROOT+"fitted/"
var ref := Image.load_from_file(TARGET+"gg.png")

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
				img.set_pixelv(at,sample)
			elif abs(dx)<=3 and original.b >= original.r:
				img.set_pixelv(at,ref.get_pixel(10,47))

func row(img: Image, y: int, step: int, keys: Array) -> void:
	for i in keys.size():
		var p: Array = keys[i]
		leg(img,Vector2i(i*step,y),Vector4i(p[0],p[1],p[2],p[3]))

func save(img: Image, file: String) -> void:
	assert(img.save_png(TARGET+file+".png")==OK)

func _initialize() -> void:
	var main := Image.load_from_file(ROOT+"ggmain.png")
	var walk := Image.load_from_file(ROOT+"walking/walk-sheet.png")
	var strike := Image.load_from_file(ROOT+"fight/fight-sheet.png")
	var motion := Image.load_from_file("res://assets/sprites/main_player/prosthesis_motion.png")
	for img in [main,walk,strike,motion]: img.convert(Image.FORMAT_RGBA8)
	main.blit_rect(ref,Rect2i(0,0,32,48),Vector2i(0,27))
	for i in range(1,4):
		main.blit_rect(ref,Rect2i(7,35,9,13),Vector2i(i*32+7,62))
	row(walk,0,32,[[12,37,9,47],[15,36,10,46],[16,36,14,47],[18,37,18,47],[17,36,16,47],[15,36,14,47]])
	row(main,327,32,[[12,35,10,47],[13,36,10,45],[11,35,9,46],[10,33,9,44],[12,32,10,40],[13,34,10,45]])
	row(main,427,32,[[17,33,14,46],[17,34,13,45],[17,35,13,44],[17,36,15,44],[18,37,17,44],[18,37,18,44],[18,37,18,44],[18,36,18,44],[17,34,16,45]])
	row(main,227,48,[[21,36,16,47],[21,36,16,44],[22,36,18,44],[24,35,23,47],[30,35,31,45],[30,36,33,45],[30,36,31,47],[28,36,28,47],[25,36,23,47]])
	var punches := [[17,37,12,47],[17,37,12,47],[17,37,12,47],[19,37,14,47],[19,37,14,47],[17,37,12,47]]
	row(main,527,48,punches)
	row(strike,0,48,punches)
	# The secondary sheet has separate keyed poses for acceleration, grapple, landings and run.
	# Restore dark trousers on the far leg before fitting the articulated leg.
	for y in motion.get_height():
		for x in motion.get_width():
			var c := motion.get_pixel(x,y)
			if c==Color("506365"): motion.set_pixel(x,y,Color("282a32"))
			if c==Color("c89a5e") and y%52>=33: motion.set_pixel(x,y,Color("483d37"))
	row(motion,0,48,[[16,40,15,49],[17,40,16,49],[19,41,18,49],[18,37,15,49],[18,36,16,43],[17,35,18,44],[18,41,18,49],[24,37,33,47],[22,35,19,45],[16,38,13,49]])
	row(motion,52,48,[[16,37,15,47],[14,38,13,46],[19,40,17,49],[19,40,17,49],[19,40,19,49],[18,41,18,49],[19,42,18,49],[14,37,11,44],[15,38,14,45],[22,36,19,44]])
	row(motion,104,48,[[16,37,14,44],[17,38,15,49],[18,37,16,43],[22,38,22,49],[31,37,34,44],[30,37,32,49],[27,38,27,49],[22,38,22,49],[18,37,16,49]])
	save(main,"hero")
	save(walk,"walk")
	save(strike,"strike")
	save(motion,"motion")
	quit()
