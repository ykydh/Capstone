
extends CharacterBody2D

@export var speed: float = 200.0
@export var jump_velocity: float = -350.0
@export var gravity: float = 980.0

@export var wall_jump_velocity: float = -350.0
@export var wall_jump_push: float = 250.0
@export var wall_slide_speed: float = 80.0

@onready var health: Health = $Health


func _ready() -> void:
	health.died.connect(_on_player_died)
	health.health_changed.connect(_on_health_changed)
	
	print("Player Health: ", health.current_health, "/", health.max_health)


func _physics_process(delta):

	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# Wall sliding
	if is_on_wall() and not is_on_floor() and velocity.y > 0 and Input.get_axis("ui_left", "ui_right") == -get_wall_normal().x:
		velocity.y = min(velocity.y, wall_slide_speed)

	# Normal jump
	if Input.is_action_just_pressed("ui_up"):
		if is_on_floor():
			velocity.y = jump_velocity

		# Wall jump
		elif is_on_wall():
			var wall_direction = get_wall_normal().x
			velocity.y = wall_jump_velocity
			velocity.x = wall_direction * wall_jump_push

	# Horizontal movement
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction != 0:
		$player_sprite.flip_h = direction < 0

	# Don't immediately override the wall jump push
	if not (Input.is_action_just_pressed("jump") and is_on_wall()):
		velocity.x = direction * speed

	move_and_slide()


func take_damage(amount: int) -> void:
	health.take_damage(amount)


func _on_player_died() -> void:
	print("PLAYER DIED!")
	# Stay in the scene so the camera keeps showing where we died behind the
	# death screen; just vanish and stop moving. Respawn reloads the level.
	$player_sprite.visible = false
	velocity = Vector2.ZERO
	set_physics_process(false)
	
func _on_health_changed(current_health: int, max_health: int) -> void:
	print("Player Health: ", current_health, "/", max_health)
