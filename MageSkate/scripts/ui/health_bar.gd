## Player health bar pinned to the top-left of the screen.
##
## Self-contained: drop scenes/ui/health_bar.tscn into any gameplay scene.
## It finds the player through the "player" group and follows that player's
## Health component.
class_name HealthBar
extends CanvasLayer

@export var player_group := &"player"

var _health: Health

@onready var _bar: ProgressBar = %Bar
@onready var _label: Label = %Value


func _ready() -> void:
	# Wait one frame so the player, and its Health, have finished _ready().
	_bind_to_player.call_deferred()


func _bind_to_player() -> void:
	var player := get_tree().get_first_node_in_group(player_group)
	if player == null:
		push_warning("HealthBar: no node in group '%s'." % player_group)
		return

	_health = player.get_node_or_null("Health") as Health
	if _health == null:
		push_warning("HealthBar: '%s' has no Health child." % player.name)
		return

	_health.health_changed.connect(_on_health_changed)
	_on_health_changed(_health.current_health, _health.max_health)


func _on_health_changed(current_health: int, max_health: int) -> void:
	_bar.max_value = max_health
	_bar.value = current_health
	_label.text = "%d / %d" % [current_health, max_health]
