extends Node2D

@export var player_controller : PlayerController
@export var animation_player : AnimationPlayer
@export var sprite : Sprite2D

var fall_speed = 0
var jump_speed = 0
var jump_tween: Tween
#var dash_tween: Tween
var anim_dash = false

func _process(delta):
	# фліпає спрайт коли біг по стіні
	if player_controller.wall_climb:
		if player_controller.get_wall_normal().x > 0:
			sprite.flip_h = true
		else:
			sprite.flip_h = false
			
	# фліпає спрайт при ковзанні по стіні
	if player_controller.is_on_wall() and player_controller.velocity.y > 0:
		if player_controller.get_wall_normal().x > 0:
			sprite.flip_h = false
		else:
			sprite.flip_h = true
	
	# фліпає спрайт коли деш в іншу сторону
	elif player_controller.dash_cd > (player_controller.full_dash_cd - 0.5) and player_controller.dash_direction.x > 0:
		sprite.flip_h = false
	elif player_controller.dash_cd > (player_controller.full_dash_cd - 0.5) and player_controller.dash_direction.x < 0:
		sprite.flip_h = true
	
	# фліпає спрайт просто при руху
	elif player_controller.direction == 1 :
		sprite.flip_h = false
	elif player_controller.direction == -1 :
		sprite.flip_h = true
		
	# грає анімацію руху
	if abs(player_controller.velocity.x) > 0.0:
		animation_player.play("move")
	elif abs(player_controller.velocity.x) == 0.0 and abs(player_controller.velocity.y) == 0.0 :
		animation_player.play("idle")
	# грає анімацію стрибка
	if player_controller.velocity.y < 0.0 and !player_controller.wall_climb:
		animation_player.play("jump")
		jump_speed = player_controller.velocity.y * -1
	# грає анімацію падіння
	elif player_controller.velocity.y > 0.0:
		animation_player.play("fall")
		fall_speed = player_controller.velocity.y
		#print(fall_speed)
	# грає анімацію Ковзання по стіні
	if player_controller.is_on_wall() and player_controller.velocity.y > 0:
		animation_player.play("wall_slide")
	# грає анімацію бігу по стіні	
	if player_controller.wall_climb:	
		animation_player.play("wall_climb")
	# грає анімацію дешу
	if player_controller.dash_cd > (player_controller.full_dash_cd - 0.3):
		animation_player.play("dash")
		

	
	# Стиснення при Стрибку
	if player_controller.velocity.y != 0.0 and jump_speed > 0.0 and !player_controller.is_on_wall():
		sprite.scale = Vector2(
			1.05 - (jump_speed / 1160),
			0.95 + (jump_speed / 1160)
		)
		
		#повернення до початкового стану
		jump_tween = create_tween()
		jump_tween.set_parallel(true)
		jump_tween.tween_property(sprite, "scale", Vector2.ONE, 0.1).set_trans(Tween.TRANS_ELASTIC)

		jump_speed = 0

	


	# Стиснення при деші
	if player_controller.dash_cd > (player_controller.full_dash_cd - 0.3):
		anim_dash = true
		# Мінус анімація стрибка
		if jump_tween and jump_tween.is_valid():
			jump_tween.kill()
		# Видалення попереднього dash Tween (Вже не потрібно)
		#if dash_tween and dash_tween.is_valid():
			#dash_tween.kill()
		sprite.scale = Vector2(1.2, 0.8)

		
	# Повернення до початкового стану після деша (Замість постійного видалення dash tween)
	if anim_dash and player_controller.dash_cd < (player_controller.full_dash_cd - 0.3):
		anim_dash = false
		var t = create_tween() #dash_tween = create_tween()
		t.set_parallel(true)
		t.tween_property(sprite, "scale", Vector2.ONE, 0.2 ).set_trans(Tween.TRANS_ELASTIC)
		
	
	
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
		
		#повернення до початкового стану
		t.tween_property(sprite, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_ELASTIC)
		t.tween_property(sprite, "position:y", -7.9, 0.1).set_trans(Tween.TRANS_ELASTIC)
		

		fall_speed = 0 	
		
