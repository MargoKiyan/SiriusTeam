extends SceneTree

var failures := 0

func check(value: bool, label: String) -> void:
	if not value:
		failures += 1
		push_error(label)

func atlas(texture: Texture2D, size: int, rows: int) -> void:
	var image := texture.get_image()
	check(image.get_size()==Vector2i(size*6,size*rows),texture.resource_path)
	for row in rows:
		var poses := {}
		for col in 6:
			var frame := image.get_region(Rect2i(col*size,row*size,size,size))
			check(frame.get_used_rect().has_area(),"Empty pose: "+texture.resource_path)
			poses[hash(frame.get_data())] = true
		check(poses.size()==6,"Repeated pose: "+texture.resource_path+" row "+str(row))

func _initialize() -> void:
	call_deferred("verify")

func verify() -> void:
	var crew = load("res://scenes/levels/house/syndicate.gd")
	for role in 5:
		atlas(crew.SHEETS[role],64 if role==4 else 48,6)
		var unit = crew.new()
		unit.role = role
		unit.skin.texture = crew.SHEETS[role]
		unit.skin.hframes = 6
		unit.skin.vframes = 6
		unit.hp = 3
		unit.pattern = ["hook","bolt","rush","hook","rush"][role]
		for mode in ["warn","strike"]:
			unit.mode = mode
			var poses := {}
			for tick in 46:
				unit.elapsed = tick/60.0
				unit.seconds = 0.76-unit.elapsed
				unit._play("Idle")
				poses[unit.skin.frame] = true
			check(poses.size()==6,"Missing "+mode+" pose for "+str(role))
		if role==4:
			unit.pattern = "quake"
			unit._play("Attack")
			check(unit.skin.frame==23,"Quake contact")
		unit.hp = 0
		unit._play("Dead")
		check(unit.skin.frame==30,"Fall start")
		unit.reel = 1.0
		unit._play("Dead")
		check(unit.skin.frame==35 and unit.skin.rotation==0.0,"Fall end")
		unit.skin.free()
		unit.free()
	atlas(load("res://scenes/objects/trials/patrol_drone.gd").ROTOR,32,4)
	print("204 atlas cells, timed attacks, quake and falls. Failures: ",failures)
	quit(1 if failures else 0)
