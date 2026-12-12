## EDITOR TOOL: draws every gesture template so you can see what they look like.
## Open scenes/gesture/gesture_preview.tscn and look at the 2D viewport.
## Not used in gameplay.
##
##   white line = the template as stored (green dot = start, red dot = end)
##   orange dots = the 32 normalized points the recognizer actually compares
@tool
extends Node2D

@export_dir var templates_dir := "res://resources/gestures":
	set(value):
		templates_dir = value
		_reload()
@export var cell_size := 220.0
@export var columns := 4
@export var show_cloud := true:
	set(value):
		show_cloud = value
		queue_redraw()
@export_tool_button("Reload templates") var reload_button := _reload

# Only exported data is read (never template methods), so this works even when
# the editor loaded the templates as data-only placeholders.
var _templates: Array[Resource] = []


func _ready() -> void:
	_reload()


func _reload() -> void:
	_templates.clear()
	for file in ResourceLoader.list_directory(templates_dir):
		# CACHE_MODE_REPLACE so edits to a .tres show up after pressing Reload.
		var resource := ResourceLoader.load(templates_dir.path_join(file), "", ResourceLoader.CACHE_MODE_REPLACE)
		if resource != null and resource.get("points") is PackedVector2Array:
			_templates.append(resource)
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var margin := 30.0
	for index in _templates.size():
		var template := _templates[index]
		var points: PackedVector2Array = template.get("points")
		# Values left at their default aren't saved in the .tres, so they can come back null.
		var stroke_ids := PackedInt32Array()
		if template.get("stroke_ids") != null:
			stroke_ids = template.get("stroke_ids")
		var origin := Vector2(index % columns, index / columns) * cell_size
		var box := cell_size - margin * 2.0

		draw_rect(Rect2(origin, Vector2.ONE * cell_size), Color(1, 1, 1, 0.15), false)
		draw_string(font, origin + Vector2(8, 20), "%s  (%d pts)" % [template.get("gesture_name"), points.size()])
		if points.size() < 2:
			continue
		var strokes := _split_strokes(points, stroke_ids)

		# Fit the raw points into the cell, keeping their proportions.
		var bounds := Rect2(points[0], Vector2.ZERO)
		for p in points:
			bounds = bounds.expand(p)
		var scale_factor := box / maxf(maxf(bounds.size.x, bounds.size.y), 0.001)
		var offset := origin + Vector2(margin, margin + 10) + (Vector2.ONE * box - bounds.size * scale_factor) / 2.0
		var to_cell := func(p: Vector2) -> Vector2: return offset + (p - bounds.position) * scale_factor

		for stroke in strokes:
			var mapped := PackedVector2Array()
			for p in stroke:
				mapped.append(to_cell.call(p))
			if mapped.size() >= 2:
				draw_polyline(mapped, Color.WHITE, 3.0, true)
			draw_circle(mapped[0], 6.0, Color.LIME_GREEN)
			draw_circle(mapped[-1], 4.0, Color.RED)

		if show_cloud:
			# The cloud is centered on (0,0) and about 1 unit wide.
			var center := origin + Vector2(cell_size / 2.0, cell_size / 2.0 + 10)
			for p in GestureRecognizer.normalize(strokes):
				draw_circle(center + p * box, 2.5, Color.ORANGE)


func _split_strokes(points: PackedVector2Array, stroke_ids: PackedInt32Array) -> Array[PackedVector2Array]:
	var strokes: Array[PackedVector2Array] = []
	var previous_id := -1
	for i in points.size():
		var id := stroke_ids[i] if i < stroke_ids.size() else 0
		if id != previous_id:
			strokes.append(PackedVector2Array())
			previous_id = id
		strokes[-1].append(points[i])
	return strokes
