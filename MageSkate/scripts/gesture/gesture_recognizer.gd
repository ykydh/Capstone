## $P point-cloud gesture recognizer (Vatavu, Anthony & Wobbrock, 2012).
##
## Pure math: no nodes, no input, no drawing. Give it the strokes a player drew
## and a list of GestureTemplates, and it returns the best match.
## Stroke order and stroke direction do not matter to $P.
@tool
class_name GestureRecognizer
extends RefCounted

## Every gesture is resampled to this many points before comparing.
const NUM_POINTS := 32


## Returns { "name": String, "score": float (0..1, higher is better), "distance": float }.
## "name" is "" when nothing could be compared (too few points or no templates).
static func recognize(strokes: Array[PackedVector2Array], templates: Array[GestureTemplate]) -> Dictionary:
	var result := {"name": "", "score": 0.0, "distance": INF}
	var cloud := normalize(strokes)
	if cloud.is_empty():
		return result

	for template in templates:
		var template_cloud := template.get_cloud()
		if template_cloud.is_empty():
			continue
		var distance := _greedy_cloud_match(cloud, template_cloud)
		if distance < result.distance:
			result.distance = distance
			result.name = template.gesture_name

	if result.name != "":
		# Same score mapping the $Q reference implementation uses.
		result.score = maxf((2.0 - result.distance) / 2.0, 0.0)
	return result


## Resample, scale and center the strokes so that position, size and drawing
## speed no longer matter. Returns an empty array if there is nothing to compare.
static func normalize(strokes: Array[PackedVector2Array]) -> PackedVector2Array:
	var points := PackedVector2Array()
	var stroke_ids := PackedInt32Array()
	for stroke_index in strokes.size():
		for point in strokes[stroke_index]:
			points.append(point)
			stroke_ids.append(stroke_index)
	if points.size() < 2:
		return PackedVector2Array()

	var cloud := _resample(points, stroke_ids, NUM_POINTS)
	cloud = _scale(cloud)
	return _translate_to_origin(cloud)


# --- Matching ---------------------------------------------------------------

static func _greedy_cloud_match(a: PackedVector2Array, b: PackedVector2Array) -> float:
	var n := a.size()
	var step := maxi(1, int(floor(pow(n, 0.5)))) # epsilon = 0.5, as in the paper
	var best := INF
	for start in range(0, n, step):
		best = minf(best, minf(_cloud_distance(a, b, start), _cloud_distance(b, a, start)))
	return best


static func _cloud_distance(a: PackedVector2Array, b: PackedVector2Array, start: int) -> float:
	var n := a.size()
	var matched := PackedByteArray()
	matched.resize(n) # zero-filled = nothing matched yet
	var total := 0.0
	var i := start
	while true:
		var nearest := -1
		var nearest_distance := INF
		for j in n:
			if matched[j] == 0:
				var d := a[i].distance_to(b[j])
				if d < nearest_distance:
					nearest_distance = d
					nearest = j
		matched[nearest] = 1
		# Points matched early get more weight than points matched late.
		var weight := 1.0 - float((i - start + n) % n) / float(n)
		total += weight * nearest_distance
		i = (i + 1) % n
		if i == start:
			break
	return total


# --- Normalization helpers --------------------------------------------------

static func _resample(points: PackedVector2Array, stroke_ids: PackedInt32Array, n: int) -> PackedVector2Array:
	var out := PackedVector2Array([points[0]])
	var interval := _path_length(points, stroke_ids) / float(n - 1)
	if interval <= 0.0:
		while out.size() < n:
			out.append(points[0])
		return out

	var pts := points.duplicate()
	var ids := stroke_ids.duplicate()
	var accumulated := 0.0
	var i := 1
	while i < pts.size():
		if ids[i] == ids[i - 1]: # never interpolate across the gap between strokes
			var d := pts[i - 1].distance_to(pts[i])
			if accumulated + d >= interval:
				var q := pts[i - 1].lerp(pts[i], (interval - accumulated) / d)
				out.append(q)
				pts.insert(i, q) # q becomes the start of the next segment
				ids.insert(i, ids[i])
				accumulated = 0.0
			else:
				accumulated += d
		i += 1

	# Floating-point rounding can leave us one point short (or over).
	while out.size() < n:
		out.append(pts[pts.size() - 1])
	out.resize(n)
	return out


static func _path_length(points: PackedVector2Array, stroke_ids: PackedInt32Array) -> float:
	var length := 0.0
	for i in range(1, points.size()):
		if stroke_ids[i] == stroke_ids[i - 1]:
			length += points[i - 1].distance_to(points[i])
	return length


static func _scale(cloud: PackedVector2Array) -> PackedVector2Array:
	var min_v := cloud[0]
	var max_v := cloud[0]
	for p in cloud:
		min_v = min_v.min(p)
		max_v = max_v.max(p)
	var size := maxf(max_v.x - min_v.x, max_v.y - min_v.y)
	if size < 0.000001:
		size = 1.0
	var out := PackedVector2Array()
	for p in cloud:
		out.append((p - min_v) / size)
	return out


static func _translate_to_origin(cloud: PackedVector2Array) -> PackedVector2Array:
	var centroid := Vector2.ZERO
	for p in cloud:
		centroid += p
	centroid /= cloud.size()
	var out := PackedVector2Array()
	for p in cloud:
		out.append(p - centroid)
	return out
