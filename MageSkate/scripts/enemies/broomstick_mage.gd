extends "res://scenes/enemies/enemy_template.gd"

@export_group("Flight")
@export var flight_min_speed: float = 50.0
@export var flight_max_speed: float = 130.0
@export var steering_interval: float = 0.8
@export var flight_acceleration: float = 180.0

@export_group("Broomstick Failure")
@export var fall_chance: float = 0.15
@export var fall_check_interval: float = 3.0
@export var fall_trigger_distance: float = 250.0
@export var fall_duration: float = 1.5
@export var fall_gravity: float = 500.0
@export var fall_horizontal_speed: float = 100.0

var flight_direction: Vector2 = Vector2.RIGHT
var current_flight_speed: float = 80.0

var steering_timer: float = 0.0
var speed_timer: float = 0.0
var fall_check_timer: float = 0.0

var is_falling: bool = false
var fall_remaining: float = 0.0


func _ready() -> void:
	print("BROOMSTICK MAGE SCRIPT ACTIVE")
	super._ready()
	

	flight_direction = Vector2.RIGHT.rotated(
		randf_range(0.0, TAU)
	)

	current_flight_speed = randf_range(
		flight_min_speed,
		flight_max_speed
	)


func update_broomstick_flight(delta: float) -> void:

	if is_dead:
		return

	if is_falling:
		update_fall(delta)
		return

	# Randomly change flight direction
	steering_timer -= delta

	if steering_timer <= 0.0:
		var random_direction = Vector2.RIGHT.rotated(
			randf_range(0.0, TAU)
		)

		if is_instance_valid(player):
			var toward_player = global_position.direction_to(
				player.global_position
			)

			flight_direction = (
				toward_player * 0.65 +
				random_direction * 0.35
			).normalized()
		else:
			flight_direction = random_direction

		steering_timer = randf_range(0.4, steering_interval)

	# Randomly change flight speed
	speed_timer -= delta

	if speed_timer <= 0.0:
		current_flight_speed = randf_range(
			flight_min_speed,
			flight_max_speed
		)

		speed_timer = randf_range(0.8, 2.0)

	# Check whether the wizard loses control
	fall_check_timer -= delta

	if fall_check_timer <= 0.0:
		fall_check_timer = fall_check_interval

		if is_instance_valid(player):
			var distance = global_position.distance_to(
				player.global_position
			)

			if distance <= fall_trigger_distance:
				if randf() < fall_chance:
					start_fall()
					return

	# Normal flight movement
	var target_velocity = (
		flight_direction * current_flight_speed
	)

	velocity = velocity.move_toward(
		target_velocity,
		flight_acceleration * delta
	)

	move_and_slide()


func start_fall() -> void:
	is_falling = true
	fall_remaining = fall_duration

	print("BROOMSTICK FAILURE!")

	velocity.y = 0.0


func update_fall(delta: float) -> void:

	if is_instance_valid(player):
		var horizontal_direction = sign(
			player.global_position.x - global_position.x
		)

		velocity.x = move_toward(
			velocity.x,
			horizontal_direction * fall_horizontal_speed,
			flight_acceleration * delta
		)

	# Gravity pulls the wizard downward
	velocity.y += fall_gravity * delta

	move_and_slide()

	fall_remaining -= delta

	if fall_remaining <= 0.0:
		is_falling = false

		flight_direction = Vector2.RIGHT.rotated(
			randf_range(0.0, TAU)
		)

		print("BROOMSTICK RECOVERED!")
