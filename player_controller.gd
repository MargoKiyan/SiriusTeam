# extends майже те саме що й using
extends CharacterBody2D
class_name PlayerController

# @export потрібен для виводу в Інспектор (те саме що й в юніті [SerializedField])

@export var speed         = 9.0  # Швидкість
@export var acceleration  = 4.0  # Сила Прискорення до максимальної швидкості
@export var decceleration = 8.0  # Сила замедлення до повної зупинки
@export var run_amplifier = 1.4  # Множник швидкості при бігу

@export var dash_power       = 8.0 # Сила Ривка 
@export var full_dash_cd     = 5.0 # кд на ривок 

@export var jump_power       = 8.0  # Сила Стрибка 
@export var wall_jump_power  = 20.0 # Сила Стрибка від Стіни

@export var wall_slide_speed     = 50.0 # Швидкість сковзання по стіні 
@export var max_count_wall_climb = 2    # Максимальна кількість бігу по стіні підряд


var wall_climb = false
var wall_time = 0.7

#@onready var enemy_default: EnemyDefault = $EnemyDefault

# Multiplier-и лише для того щоб в Інспекторі було простіше налаштовувати
var speed_multiplier = 10.0
var target_speed = speed * speed_multiplier
var acceleration_multiplier = 54.0



var jump_multiplier = -30.0 # Мінусове, бо в Godot Вверх по вертикалі - це Мінус по "У"

var dash_multiplier = 32.0

var current_speed = 0.0 # Потрібна для визначення швидкості на 1 кадр раніше ніж зараз
#coyote механіка
var coyote_time = 0.1 #час щоб стрибнути після краю
var coyote = 0.1 
var wall_coyote = 0.1
var coyote_direction = 0

var wall_jumping = false
var direction = 0
var current_direction = 0

var can_dash = true
var is_dashing = false
var dash_direction = Vector2.ZERO
var dash_cd = 0.0


var godmode = false 


# Отримати гравітацію з налаштуваннь проекту щоб була синхронізавана з RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")



func wall_climbing():
	wall_time = 0.7
	max_count_wall_climb -= 1
	wall_climb = true
	velocity.y = (jump_power * jump_multiplier) / 2
	print (max_count_wall_climb)
	#print("wall run")

func charge_dash(dash_direction):
	velocity = dash_direction * dash_power * dash_multiplier
	
	can_dash = false
	is_dashing = true
	dash_cd = full_dash_cd	

func _input(event):
	# Стрибок.
	if event.is_action_pressed("jump"):
		if is_on_floor():
			velocity.y = jump_power * jump_multiplier
			coyote = -0.5
		
		elif is_on_wall():
			velocity.x = get_wall_normal().x * wall_jump_power * speed_multiplier
			velocity.y = jump_power * jump_multiplier
			wall_jumping = true
			direction = direction * -1
		
		elif wall_coyote > 0:
			velocity.x = coyote_direction * wall_jump_power * speed_multiplier
			velocity.y = jump_power * jump_multiplier
			wall_jumping = true
			direction = direction * -1
			#print("Jump by Coyote")
		
		elif coyote > 0 and velocity.y >= 0 : #Стрибок після краю
			#print("jump by coyot")
			velocity.y = jump_power * jump_multiplier
			coyote = -0.5
			
	# Для прострибування / пролазування вверх по стіні
	if event.is_action_pressed("move_up") and is_on_wall() and max_count_wall_climb > 0:
		wall_climbing()
		
			
			
			
	# Для прострибування скрізь платформу вниз
	if event.is_action_pressed("move_down"):
		set_collision_mask_value(10, false)
	else:
		set_collision_mask_value(10, true)
		
	# Ривок - Деш
	if event.is_action_pressed("dash") and can_dash and dash_cd < 0:
		dash_direction = global_position.direction_to(get_global_mouse_position())
		charge_dash(dash_direction)
		
	if event.is_action_pressed("charge") and GameManager.able_charge:
		dash_direction = global_position.direction_to(GameManager.charge_point.global_position)
		velocity = dash_direction * dash_power * dash_multiplier * 2
	
	# Режим Бога, для дебаг та тесту
	if event.is_action_pressed("god_mode"):
		if !godmode:
			speed = 15.0
			jump_power    = 12.0
			acceleration  = 15.0
			decceleration = 15.0
			dash_power    = 12.0
			full_dash_cd  = 0.6
			dash_cd       = 0
			godmode=true
			print("GodMode Enabled")
		else:
			speed = 9.0
			jump_power     = 8.0
			acceleration   = 5.0
			decceleration  = 10.0
			dash_power     = 8.0
			full_dash_cd   = 5.0
			godmode=false
			print("GodMode Disabled")
	
	# Стрибок на наступний рівень , працює якщо ти в режимі Бога
	if event.is_action_pressed("skip") and godmode:
		GameManager.next_level()

	
func _physics_process(delta):
	# Додає гравітацію - постійно пришвидшує падіння 
	if not is_on_floor() and not wall_climb:
		velocity.y += gravity * delta
		# Сковзання/Слайд по стіні
		if (is_on_wall() or wall_coyote > 0) and velocity.y > 0:
			velocity.y = wall_slide_speed
	
	if is_on_floor():
		coyote = coyote_time  #час на Стрибок після краю
		can_dash = true
		if !wall_climb:
			max_count_wall_climb = 2
	else:
		coyote -= delta
		
	if is_on_wall():
		wall_coyote=coyote_time
		coyote_direction = get_wall_normal().x
	else:
		wall_coyote -= delta

	dash_cd -= delta

	if wall_climb : 
		velocity.y = move_toward(
			velocity.y,
			0,
			acceleration * acceleration_multiplier * delta
		)
		#print("climbing")
		#print(velocity.y)
		wall_time -= delta
		if not is_on_wall():
			wall_climb = false
			
	
	if wall_time < 0:
		wall_climb = false

	# Отримує інпути для направлення , -1 = ліво, 0 = стоїш , 1 = право
	direction = Input.get_axis("move_left", "move_right")

	
	# цей if відповідає за те коли ти хочеш піти в іншу сторону 
	# і щоб в тебе було менше сповільнення ніж коли ти просто відпускаєш ходьбу
	if current_direction != direction and direction != 0 and current_direction != 0:
		velocity.x = move_toward(
			velocity.x,
			0,
			(decceleration * 2) * (acceleration_multiplier * 3) * delta
		)
		#print("changed direction")
	
	target_speed = speed * speed_multiplier
	
	#Біг
	if Input.is_action_pressed("run"):
		target_speed *= run_amplifier

	#рух
	if !is_dashing:
		if direction and !wall_jumping:
			velocity.x = move_toward(
				velocity.x,
				direction * target_speed,
				acceleration * acceleration_multiplier * delta
			)
		else:
			velocity.x = move_toward(
				velocity.x,
				0,
				decceleration * acceleration_multiplier * delta
			)
		#if velocity.x != 0:
			#print("decelerating")
			
			
	
	if ( ( abs(current_speed) > 120 and is_on_wall() ) and ( (is_on_floor()) or (dash_cd > (full_dash_cd - 0.3)) ) ) : # max_count_wall_climb > 0:
		wall_climbing()
		
	#print(velocity.x)
	
	current_speed =velocity.x
	
	wall_jumping = false
	move_and_slide()

	if is_dashing:
		is_dashing = false

	if direction != 0:
		current_direction = direction
	
	if position.y > 150 :
		GameManager.start_new_game()

	

	

#func _on_body_entered(body):
	#if body is EnemyDefault and can_dash:
		#enemy_default.dead_by_dash()
		#print("touched")
