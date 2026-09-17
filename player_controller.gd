# extends майже те саме що й using
extends CharacterBody2D
class_name PlayerController

# @export потрібен для виводу в Інспектор (те саме що й в юніті [SerializedField])

@export var speed         = 9.0  # Швидкість
@export var acceleration  = 4.0  # Сила Прискорення до максимальної швидкості
@export var decceleration = 8.0  # Сила замедлення до повної зупинки
@export var run_amplifier = 1.4  # Множник швидкості при бігу

@export var dash_power       = 20.0 # Сила Ривка 

@export var jump_power       = 8.0  # Сила Стрибка 
@export var wall_jump_power  = 20.0 # Сила Стрибка від Стіни

@export var wall_slide_speed = 50.0 # Швидкість сковзання по стіні 

#@onready var enemy_default: EnemyDefault = $EnemyDefault

# Multiplayer-и лише для того щоб в Інспекторі було простіше налаштовувати
var speed_multiplier = 10
var target_speed = speed * speed_multiplier
var acceleration_multiplier = 54

var jump_multiplier = -30.0 # Мінусове, бо в Godot Вверх по вертикалі - це Мінус по "У"

#coyote механіка
var coyote_time = 0.1 #час щоб стрибнути після краю
var coyote = 0.1 

var can_dash = true
var wall_jumping = false
var direction = 0
var current_direction = 0



var godmode = false 


# Отримати гравітацію з налаштуваннь проекту щоб була синхронізавана з RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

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
		
		elif coyote > 0 and velocity.y >= 0 : #Стрибок після краю
			#print("jump by coyot")
			velocity.y = jump_power * jump_multiplier
			coyote = -0.5
			
			
	# Для прострибування скрізь платформу вниз
	if event.is_action_pressed("move_down"):
		set_collision_mask_value(10, false)
	else:
		set_collision_mask_value(10, true)
		
	# Ривок - Деш
	if event.is_action_pressed("dash") and !is_on_floor() and can_dash:
		position.x += direction * dash_power
		can_dash = false
		
		
	# Режим Бога, для дебаг та тесту
	if event.is_action_pressed("god_mode"):
		if !godmode:
			speed = 15.0
			jump_power = 12.0
			acceleration = 15.0
			decceleration = 15.0
			godmode=true
			print("GodMode Enabled")
		else:
			speed = 9.0
			jump_power = 8.0
			acceleration = 5.0
			decceleration = 10.0
			godmode=false
			print("GodMode Disabled")
	
	# Стрибок на наступний рівень , працює якщо ти в режимі Бога
	if event.is_action_pressed("skip") and godmode:
		GameManager.next_level()

	

	
func _physics_process(delta):
	# Додає гравітацію - постійно пришвидшує падіння 
	if not is_on_floor():
		velocity.y += gravity * delta
		# Сковзання/Слайд по стіні
		if is_on_wall() and velocity.y > 0:
			velocity.y = wall_slide_speed
	
	if is_on_floor(): #Стрибок після краю
		coyote = coyote_time
		can_dash = true
	else:
		coyote -= delta
		

	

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

	#print(velocity.x)

	wall_jumping = false
	move_and_slide()
	if direction != 0:
		current_direction = direction

#func _on_body_entered(body):
	#if body is EnemyDefault and can_dash:
		#enemy_default.dead_by_dash()
		#print("touched")
