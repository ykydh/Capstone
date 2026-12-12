## A UI control that draws a gesture's shape (its "sigil"), scaled to fit.
## Reusable anywhere: set `template` and it redraws. Shows in the editor too.
@tool
class_name SigilView
extends Control

@export var template: GestureTemplate:
	set(value):
		template = value
		queue_redraw()
@export var line_color := Color(0.55, 0.85, 1.0)
@export var line_width := 5.0
@export var padding := 20.0
## Marks where to start drawing.
@export var show_start_dot := true


func _draw() -> void:
	if template == null or template.points.size() < 2:
		return
	var points := template.points
	var bounds := Rect2(points[0], Vector2.ZERO)
	for p in points:
		bounds = bounds.expand(p)

	var area := size - Vector2.ONE * padding * 2.0
	var longest := maxf(maxf(bounds.size.x, bounds.size.y), 0.001)
	var scale_factor := minf(area.x, area.y) / longest
	var offset := Vector2.ONE * padding + (area - bounds.size * scale_factor) / 2.0

	for stroke in template.get_strokes():
		var mapped := PackedVector2Array()
		for p in stroke:
			mapped.append(offset + (p - bounds.position) * scale_factor)
		if mapped.size() >= 2:
			draw_polyline(mapped, line_color, line_width, true)
		if show_start_dot:
			draw_circle(mapped[0], line_width * 1.4, Color.LIME_GREEN)
