## One known gesture: a name plus the points of an example drawing.
## Saved as a .tres file in resources/gestures/. Size and position of the points
## do not matter; the recognizer normalizes them.
@tool
class_name GestureTemplate
extends Resource

## e.g. "circle".
@export var gesture_name := ""
## Every point of the example drawing, all strokes one after another.
@export var points := PackedVector2Array()
## Which stroke each point belongs to.
## Empty for a single-stroke gesture.
@export var stroke_ids := PackedInt32Array()

var _cloud := PackedVector2Array()


## The normalized point cloud.
func get_cloud() -> PackedVector2Array:
	if _cloud.is_empty():
		_cloud = GestureRecognizer.normalize(get_strokes())
	return _cloud


func get_strokes() -> Array[PackedVector2Array]:
	var strokes: Array[PackedVector2Array] = []
	var previous_id := -1
	for i in points.size():
		var id := stroke_ids[i] if i < stroke_ids.size() else 0
		if id != previous_id:
			strokes.append(PackedVector2Array())
			previous_id = id
		strokes[-1].append(points[i])
	return strokes


static func from_strokes(new_name: String, strokes: Array[PackedVector2Array]) -> GestureTemplate:
	var template := GestureTemplate.new()
	template.gesture_name = new_name
	for stroke_index in strokes.size():
		for p in strokes[stroke_index]:
			template.points.append(p)
			template.stroke_ids.append(stroke_index)
	return template
