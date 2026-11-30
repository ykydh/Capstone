extends CharacterBody2D

@export var randomize_speed: bool = false
@export var move_speed: float = 100.0
@export var attack_range: float = 40.0
@export var attack_damage: int = 10
@export var attack_cooldown: float = 1.0
@export var min_speed: float = 40.0
@export var max_speed: float = 75.0
@export var preferred_distance: float = 150.0
@export var distance_tolerance: float = 25.0

@onready var health: Health = $Health

var player: Node2D = null
var spawn_position: Vector2
var is_dead: bool = false
var can_attack: bool = true


func _ready() -> void:
	health.died.connect(_on_enemy_died)

	print("ENEMY SCRIPT IS RUNNING!")
	spawn_position = global_position
	if randomize_speed:
		move_speed = randf_range(min_speed, max_speed)

# Enemy death
func _on_enemy_died() -> void:
	is_dead = true
	print("Enemy died!")
	queue_free()


# Check whether player exists
func can_see_player() -> bool:
	return is_instance_valid(player)


# Check attack distance
func is_player_in_attack_range() -> bool:
	if not is_instance_valid(player):
		return false
	
	#print("Attack Range")
	return global_position.distance_to(
		player.global_position
	) <= attack_range


# Move toward player
func move_toward_player() -> void:
	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		print("Searching")
		move_and_slide()
		return

	var direction: Vector2 = global_position.direction_to(
		player.global_position
	)
	
	velocity = direction * move_speed
	 #print("Chase")
	move_and_slide()


func maintain_distance() -> void:
	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var distance = global_position.distance_to(player.global_position)

	var direction = global_position.direction_to(player.global_position)

	if distance > preferred_distance + distance_tolerance:
		# Player is too far: approach
		velocity = direction * move_speed
		print("Approaching player")

	elif distance < preferred_distance - distance_tolerance:
		# Player is too close: retreat
		velocity = -direction * move_speed
		print("Retreating from player")

	else:
		# At preferred distance: stop
		velocity = Vector2.ZERO
		print("Maintaining distance")

	move_and_slide()


# Receive damage from player
func take_damage(amount: int) -> void:
	if is_dead:
		return

	health.take_damage(amount)


# Stop enemy
func stop_moving() -> void:
	velocity = Vector2.ZERO
	move_and_slide()


# Attack player
func perform_attack() -> void:
	if not can_attack or not is_instance_valid(player):
		return

	stop_moving()

	print("Enemy attacks!")
	player.take_damage(attack_damage)

	can_attack = false
	await get_tree().create_timer(attack_cooldown).timeout

	if is_inside_tree() and not is_dead:
		can_attack = true




func _on_area_2d_body_entered(body: Node2D) -> void:
	print("!!! DETECTION SIGNAL FIRED !!!")
	print("Detected: ", body.name)

	if body.is_in_group("player"):
		player = body
		print("ENEMY DETECTED PLAYER!")



func _on_area_2d_body_exited(body: Node2D) -> void:
	print("!!! BODY EXITED !!!")

	if body == player:
		player = null
