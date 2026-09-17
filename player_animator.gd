extends Node2D

@export var player_controller : PlayerController
@export var animation_player : AnimationPlayer
@export var sprite : Sprite2D

var fall_speed = 0
var jump_speed = 0

func _process(delta):
	# фліпає спрайт по горизонталі
	if player_controller.is_on_wall() and player_controller.velocity.y > 0:
		if player_controller.get_wall_normal().x > 0:
			sprite.flip_h = false
		else:
			sprite.flip_h = true

	elif player_controller.direction == 1:
		sprite.flip_h = false

	elif player_controller.direction == -1:
		sprite.flip_h = true
		
	# грає анімацію руху
	if abs(player_controller.velocity.x) > 0.0:
		animation_player.play("move")
	else:
		animation_player.play("idle")
	# грає анімацію стрибка
	if player_controller.velocity.y < 0.0:
		animation_player.play("jump")
		jump_speed = player_controller.velocity.y * -1
	elif player_controller.velocity.y > 0.0:
		animation_player.play("fall")
		fall_speed = player_controller.velocity.y
		#print(fall_speed)
		
	
	# Стиснення при Стрибку
	if player_controller.velocity.y != 0.0 and jump_speed > 0.0 and !player_controller.is_on_wall():
		#Пояснення формули нижче
		sprite.scale = Vector2(1.05-(jump_speed/1160), 0.95+(jump_speed/1160))
		var t = create_tween()
		t.set_parallel(true)
		t.tween_property(sprite, "scale", Vector2.ONE, 0.1).set_trans(Tween.TRANS_ELASTIC)
		jump_speed = 0
	
	# Стиснення при приземлені
	if player_controller.velocity.y == 0.0 and fall_speed > 0.0:
		
		#print("land!")
		#Пояснення для команди: я розробив формулу Сам
		#Суть формули в тому що: при приземленні я вирахував 
		#ідеальне відношення Стиснення персонажа після прижка це - (1.2 , 0.8)
		#швидкість падіння при звичайному прижку 233 (233/1160 = 0.2)
		
		sprite.scale = Vector2(1.0+(fall_speed/1160), 1.0-(fall_speed/1160))

		var t = create_tween()
		t.set_parallel(true)
		sprite.position.y += 2 
		t.tween_property(sprite, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_ELASTIC)
		t.tween_property(sprite, "position:y", -7.9, 0.1).set_trans(Tween.TRANS_ELASTIC)
		

		fall_speed = 0 	
		
