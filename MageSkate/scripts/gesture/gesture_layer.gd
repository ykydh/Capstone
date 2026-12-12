## Lets the player draw a symbol on screen and reports which gesture it was.
##
## Self-contained: drop gesture_layer.tscn into any gameplay scene and connect
## its signals. It knows nothing about the player or spells.
##
## Hold the draw button (left mouse by default), draw, and release.
## One press-and-release is one gesture.
class_name GestureLayer
extends CanvasLayer

signal gesture_recognized(gesture_name: String, score: float)
signal gesture_failed()

## Turn drawing on or off at runtime, e.g. until the player unlocks spells.
@export var enabled := true
## Matches scoring below this count as failed (0..1).
@export_range(0.0, 1.0, 0.01) var min_score := 0.45
## Every GestureTemplate (.tres) in this folder is loaded as a known gesture.
@export_dir var templates_dir := "res://resources/gestures"
@export var draw_button: MouseButton = MOUSE_BUTTON_LEFT
## Prints the best match and score after every drawing.
@export var debug_print := true
## Recording mode: if not empty, each drawing is saved as a new template with
## this name (in templates_dir) instead of being recognized.
## Only works when running from the editor.
@export var record_as := ""

## Ignore mouse movement smaller than this many pixels (keeps point counts low).
const MIN_POINT_DISTANCE := 3.0

var templates: Array[GestureTemplate] = []

var _stroke := PackedVector2Array()
var _drawing := false

@onready var _line: Line2D = $Line2D


func _ready() -> void:
	load_templates()


func load_templates() -> void:
	templates.clear()
	# list_directory also works in exported builds, where .tres files get renamed.
	for file in ResourceLoader.list_directory(templates_dir):
		var resource := load(templates_dir.path_join(file))
		if resource is GestureTemplate:
			templates.append(resource)
	if debug_print:
		print("GestureLayer: loaded %d gesture templates from %s" % [templates.size(), templates_dir])


func _unhandled_input(event: InputEvent) -> void:
	if not enabled:
		if _drawing:
			_cancel()
		return

	if event is InputEventMouseButton and event.button_index == draw_button:
		if event.pressed:
			_start(event.position)
		elif _drawing:
			_finish()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _drawing:
		if _stroke.is_empty() or _stroke[-1].distance_to(event.position) >= MIN_POINT_DISTANCE:
			_stroke.append(event.position)
			_line.add_point(event.position)


func _start(at: Vector2) -> void:
	_drawing = true
	_stroke = PackedVector2Array([at])
	_line.clear_points()
	_line.add_point(at)


func _finish() -> void:
	_drawing = false
	var strokes: Array[PackedVector2Array] = [_stroke]
	_line.clear_points()

	if _stroke.size() < 5:
		return # a click, not a drawing

	if record_as != "":
		_record(strokes)
		return

	var result := GestureRecognizer.recognize(strokes, templates)
	if debug_print:
		print("GestureLayer: best match '%s' score %.2f" % [result.name, result.score])
	if result.name != "" and result.score >= min_score:
		gesture_recognized.emit(result.name, result.score)
	else:
		gesture_failed.emit()


# Drop a half-finished drawing when the game pauses (e.g. the spellbook opens).
func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED and _drawing:
		_cancel()


func _cancel() -> void:
	_drawing = false
	_stroke.clear()
	_line.clear_points()


func _record(strokes: Array[PackedVector2Array]) -> void:
	var template := GestureTemplate.from_strokes(record_as, strokes)
	DirAccess.make_dir_recursive_absolute(templates_dir)
	var path := templates_dir.path_join("%s_%d.tres" % [record_as, Time.get_unix_time_from_system()])
	var error := ResourceSaver.save(template, path)
	if error == OK:
		templates.append(template)
		print("GestureLayer: recorded '%s' to %s" % [record_as, path])
	else:
		push_error("GestureLayer: could not save %s (error %d)" % [path, error])
