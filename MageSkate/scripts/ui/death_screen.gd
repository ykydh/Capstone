## "You died" overlay with a Respawn button.
##
## Self-contained: drop scenes/ui/death_screen.tscn into any gameplay scene.
## It finds the player through the "player" group and appears when that
## player's Health emits died. The game is paused behind a see-through
## overlay; Respawn reloads the level, which puts the player back at the
## start with full health and resets every enemy to its starting position.
class_name DeathScreen
extends CanvasLayer

signal shown()

@export var player_group := &"player"

@onready var _overlay: Control = %Overlay
@onready var _respawn_button: Button = %RespawnButton


func _ready() -> void:
	# Keep running while the game is paused behind the overlay.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_overlay.visible = false
	_respawn_button.pressed.connect(respawn)
	# Wait one frame so the player, and its Health, have finished _ready().
	_bind_to_player.call_deferred()


func _bind_to_player() -> void:
	var player := get_tree().get_first_node_in_group(player_group)
	if player == null:
		push_warning("DeathScreen: no node in group '%s'." % player_group)
		return

	var health := player.get_node_or_null("Health") as Health
	if health == null:
		push_warning("DeathScreen: '%s' has no Health child." % player.name)
		return

	health.died.connect(show_screen)


func show_screen() -> void:
	if _overlay.visible:
		return
	get_tree().paused = true
	_overlay.visible = true
	_respawn_button.grab_focus()
	shown.emit()


func respawn() -> void:
	# Pausing survives a scene reload, so clear it first.
	get_tree().paused = false
	get_tree().reload_current_scene()
