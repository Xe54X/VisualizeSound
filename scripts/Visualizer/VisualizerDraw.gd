class_name VisualizerDraw
extends RefCounted

#=============================================================================#
const FREQ_MIN := 50.0
const FREQ_MAX := 16000.0
const MIN_BAR_LEN := 2.0

#=============================================================================#
static func draw_line_mode(canvas: CanvasItem, spectrum: AudioEffectSpectrumAnalyzerInstance, area: Vector2, bars: int, line_width: float = 3.0, low_strength: float = 1.0, high_strength: float = 1.0, rotation_angle: float = 0.0, ray_color: Color = Color.WHITE) -> void:
	bars = max(bars, 1)
	var viz_w: float = min(area.x, 800.0)
	var viz_h: float = min(area.y, 300.0)
	var origin_x: float = (area.x - viz_w) / 2.0
	var origin_y: float = (area.y - viz_h) / 2.0
	var bar_w: float = viz_w / float(bars)
	var pivot: Vector2 = Vector2(area.x / 2.0, origin_y + viz_h)
	for i in bars:
		var f0: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, float(i) / float(bars))
		var f1: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, float(i + 1) / float(bars))
		var mag: float = spectrum.get_magnitude_for_frequency_range(f0, f1).length()
		var t: float = float(i) / float(max(bars - 1, 1))
		var strength: float = lerp(low_strength, high_strength, t)
		var bar_h: float = max(mag * 100.0 * strength, MIN_BAR_LEN)
		var w: float = clamp(line_width, 1.0, bar_w)
		var x: float = origin_x + (i + 0.5) * bar_w - w * 0.5
		var y: float = origin_y + viz_h - bar_h
		canvas.draw_set_transform(pivot, rotation_angle, Vector2.ONE)
		canvas.draw_rect(Rect2(Vector2(x, y) - pivot, Vector2(w, bar_h)), ray_color)
		canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

#=============================================================================#
static func draw_circle_mode(canvas: CanvasItem, spectrum: AudioEffectSpectrumAnalyzerInstance, area: Vector2, bars: int, line_width: float = 3.0, base_radius: float = 0.0, low_strength: float = 1.0, high_strength: float = 1.0, rotation_angle: float = 0.0, ray_color: Color = Color.WHITE) -> void:
	bars = max(bars, 1)
	var center: Vector2 = area / 2.0
	for i in bars:
		var f0: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, float(i) / float(bars))
		var f1: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, float(i + 1) / float(bars))
		var mag: float = spectrum.get_magnitude_for_frequency_range(f0, f1).length()
		var t: float = float(i) / float(max(bars - 1, 1))
		var strength: float = lerp(low_strength, high_strength, t)
		var bar_len: float = max(mag * 100.0 * strength, MIN_BAR_LEN)
		var angle: float = TAU * (float(i) + 0.5) / float(bars) + rotation_angle
		var dir: Vector2 = Vector2(cos(angle), sin(angle))
		var inner: Vector2 = center + dir * base_radius
		var outer: Vector2 = center + dir * (base_radius + bar_len)
		canvas.draw_line(inner, outer, ray_color, line_width)

#=============================================================================#
static func draw_square_mode(canvas: CanvasItem, spectrum: AudioEffectSpectrumAnalyzerInstance, area: Vector2, bars: int, line_width: float = 3.0, base_radius: float = 0.0, low_strength: float = 1.0, high_strength: float = 1.0, rotation_angle: float = 0.0, ray_color: Color = Color.WHITE) -> void:
	bars = max(bars, 1)
	var center: Vector2 = area / 2.0
	var half: float = max(base_radius, 1.0)
	var total_len: float = half * 8.0
	var rot := Transform2D(rotation_angle, Vector2.ZERO)
	for i in bars:
		var f0: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, float(i) / float(bars))
		var f1: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, float(i + 1) / float(bars))
		var mag: float = spectrum.get_magnitude_for_frequency_range(f0, f1).length()
		var t: float = float(i) / float(max(bars - 1, 1))
		var strength: float = lerp(low_strength, high_strength, t)
		var bar_len: float = max(mag * 100.0 * strength, MIN_BAR_LEN)
		var frac: float = (float(i) + 0.5) / float(bars)
		var dist: float = frac * total_len
		var p: Vector2
		var normal: Vector2
		if dist < half * 2.0:
			p = Vector2(half, -half + dist)
			normal = Vector2(1, 0)
		elif dist < half * 4.0:
			p = Vector2(half - (dist - half * 2.0), half)
			normal = Vector2(0, 1)
		elif dist < half * 6.0:
			p = Vector2(-half, half - (dist - half * 4.0))
			normal = Vector2(-1, 0)
		else:
			p = Vector2(-half + (dist - half * 6.0), -half)
			normal = Vector2(0, -1)
		var world_p: Vector2 = center + rot * p
		var world_n: Vector2 = rot * normal
		canvas.draw_line(world_p, world_p + world_n * bar_len, ray_color, line_width)

#=============================================================================#
static func draw_triangle_mode(canvas: CanvasItem, spectrum: AudioEffectSpectrumAnalyzerInstance, area: Vector2, bars: int, line_width: float = 3.0, base_radius: float = 0.0, low_strength: float = 1.0, high_strength: float = 1.0, rotation_angle: float = 0.0, ray_color: Color = Color.WHITE) -> void:
	bars = max(bars, 1)
	var center: Vector2 = area / 2.0
	var half: float = max(base_radius, 1.0)
	var rot := Transform2D(rotation_angle, Vector2.ZERO)
	var v0: Vector2 = Vector2(0.0, -half)
	var v1: Vector2 = Vector2(-half * 0.866025, half * 0.5)
	var v2: Vector2 = Vector2(half * 0.866025, half * 0.5)
	var verts: Array[Vector2] = [v0, v1, v2]
	var side_len: float = (v1 - v0).length()
	var total_len: float = side_len * 3.0
	for i in bars:
		var f0: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, float(i) / float(bars))
		var f1: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, float(i + 1) / float(bars))
		var mag: float = spectrum.get_magnitude_for_frequency_range(f0, f1).length()
		var t: float = float(i) / float(max(bars - 1, 1))
		var strength: float = lerp(low_strength, high_strength, t)
		var bar_len: float = max(mag * 100.0 * strength, MIN_BAR_LEN)
		var frac: float = (float(i) + 0.5) / float(bars)
		var dist: float = frac * total_len
		var side: int = int(dist / side_len) % 3
		var local_dist: float = dist - side * side_len
		var a: Vector2 = verts[side]
		var b: Vector2 = verts[(side + 1) % 3]
		var edge: Vector2 = b - a
		var p: Vector2 = a + edge.normalized() * local_dist
		var n: Vector2 = Vector2(-edge.y, edge.x).normalized()
		if n.dot(p) < 0.0:
			n = -n
		var world_p: Vector2 = center + rot * p
		var world_n: Vector2 = rot * n
		canvas.draw_line(world_p, world_p + world_n * bar_len, ray_color, line_width)

#=============================================================================#
