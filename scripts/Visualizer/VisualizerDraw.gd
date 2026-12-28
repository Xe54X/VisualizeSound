class_name VisualizerDraw
extends RefCounted

#=============================================================================#
const FREQ_MIN := 50.0
const FREQ_MAX := 16000.0
const MIN_BAR_LEN := 2.0
const CORNER_SEGMENTS := 8

#=============================================================================#
static func _band_magnitude(spectrum: AudioEffectSpectrumAnalyzerInstance, i: int, bars: int, frequency_shift: float, reflect_high: bool = false) -> float:
	var log_range: float = log(FREQ_MAX / FREQ_MIN) / log(2.0)
	var shift_octaves: float = -frequency_shift / 12.0
	var f0_frac: float = float(i) / float(bars) + shift_octaves / log_range
	var f1_frac: float = float(i + 1) / float(bars) + shift_octaves / log_range
	var f0: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, fposmod(f0_frac, 1.0))
	var f1: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, fposmod(f1_frac, 1.0))
	var mag: float
	if f1 >= f0:
		mag = spectrum.get_magnitude_for_frequency_range(f0, f1).length()
	else:
		# Полоса пересекает шов: взвешиваем обе части по логарифмической ширине
		var log_max: float = log(FREQ_MAX)
		var log_min: float = log(FREQ_MIN)
		var part1_frac: float = (log_max - log(f0)) / (log_max - log_min)
		var part2_frac: float = (log(f1) - log_min) / (log_max - log_min)
		var m1: float = spectrum.get_magnitude_for_frequency_range(f0, FREQ_MAX).length()
		var m2: float = spectrum.get_magnitude_for_frequency_range(FREQ_MIN, f1).length()
		mag = m1 * part1_frac + m2 * part2_frac
	if reflect_high and frequency_shift != 0.0:
		# Зеркальная копия: высокие частоты отражаются от низких
		var f0_frac_r: float = float(i) / float(bars) - shift_octaves / log_range
		var f1_frac_r: float = float(i + 1) / float(bars) - shift_octaves / log_range
		var f0_r: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, fposmod(f0_frac_r, 1.0))
		var f1_r: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, fposmod(f1_frac_r, 1.0))
		var mag_r: float
		if f1_r >= f0_r:
			mag_r = spectrum.get_magnitude_for_frequency_range(f0_r, f1_r).length()
		else:
			mag_r = spectrum.get_magnitude_for_frequency_range(f0_r, FREQ_MAX).length()
		mag = (mag + mag_r) * 0.5
	return mag

#=============================================================================#
static func draw_line_mode(canvas: CanvasItem, spectrum: AudioEffectSpectrumAnalyzerInstance, area: Vector2, bars: int, line_width: float = 3.0, low_strength: float = 1.0, high_strength: float = 1.0, rotation_angle: float = 0.0, ray_color: Color = Color.WHITE, corner_radius: float = 0.0, round_top_only: bool = true, mirrored: bool = false, frequency_shift: float = 0.0, mirror_frequency_shift: bool = false) -> void:
	bars = max(bars, 1)
	var viz_w: float = min(area.x, 800.0)
	var viz_h: float = min(area.y, 300.0)
	var origin_x: float = (area.x - viz_w) / 2.0
	var origin_y: float = (area.y - viz_h) / 2.0
	var bar_w: float = viz_w / float(bars)
	var center_y: float = origin_y + viz_h * 0.5
	var pivot: Vector2 = Vector2(area.x / 2.0, center_y)
	for i in bars:
		var mag: float = _band_magnitude(spectrum, i, bars, frequency_shift, mirror_frequency_shift)
		var t: float = float(i) / float(max(bars - 1, 1))
		var strength: float = lerp(low_strength, high_strength, t)
		var bar_h: float = max(mag * 100.0 * strength, MIN_BAR_LEN)
		var w: float = clamp(line_width, 1.0, bar_w)
		var x: float = origin_x + (i + 0.5) * bar_w - w * 0.5
		var r: float = min(corner_radius, w * 0.5)
		var xf := Transform2D(rotation_angle, pivot) * Transform2D(0.0, -pivot)
		if mirrored:
			var rect_top := Rect2(Vector2(x, center_y - bar_h), Vector2(w, bar_h))
			var poly_top: PackedVector2Array
			var poly_bottom: PackedVector2Array
			if round_top_only:
				poly_top = _rounded_rect_polygon(rect_top, r, true, true)
				var rect_bottom := Rect2(Vector2(x, center_y), Vector2(w, bar_h))
				poly_bottom = _rounded_rect_polygon(rect_bottom, r, true, true)
				var mid_y: float = center_y + bar_h * 0.5
				for j in poly_bottom.size():
					poly_bottom[j] = Vector2(poly_bottom[j].x, 2.0 * mid_y - poly_bottom[j].y)
			else:
				poly_top = _rounded_rect_polygon(rect_top, r, true, false)
				var rect_bottom := Rect2(Vector2(x, center_y), Vector2(w, bar_h))
				poly_bottom = _rounded_rect_polygon(rect_bottom, r, true, false)
			_draw_transformed_poly(canvas, poly_top, xf, ray_color)
			_draw_transformed_poly(canvas, poly_bottom, xf, ray_color)
		else:
			var rect := Rect2(Vector2(x, center_y - bar_h), Vector2(w, bar_h))
			var poly := _rounded_rect_polygon(rect, r, true, round_top_only)
			_draw_transformed_poly(canvas, poly, xf, ray_color)

#=============================================================================#
static func draw_circle_mode(canvas: CanvasItem, spectrum: AudioEffectSpectrumAnalyzerInstance, area: Vector2, bars: int, line_width: float = 3.0, base_radius: float = 0.0, low_strength: float = 1.0, high_strength: float = 1.0, rotation_angle: float = 0.0, ray_color: Color = Color.WHITE, corner_radius: float = 0.0, round_top_only: bool = true, mirrored: bool = false, frequency_shift: float = 0.0, mirror_frequency_shift: bool = false) -> void:
	bars = max(bars, 1)
	var center: Vector2 = area / 2.0
	var w: float = line_width
	var r: float = min(corner_radius, w * 0.5)
	if mirrored:
		var half_bars: int = max(int(bars / 2.0), 1)
		for i in half_bars:
			var mag: float = _band_magnitude(spectrum, i, half_bars, frequency_shift, mirror_frequency_shift)
			var t: float = float(i) / float(max(half_bars - 1, 1))
			var strength: float = lerp(low_strength, high_strength, t)
			var bar_len: float = max(mag * 100.0 * strength, MIN_BAR_LEN)
			var frac: float = (float(i) + 0.5) / float(half_bars)
			var angle_right_local: float = -PI * 0.5 + frac * PI
			var angle_left_local: float = PI - angle_right_local
			var angle_right: float = angle_right_local + rotation_angle
			var angle_left: float = angle_left_local + rotation_angle
			var dir_right: Vector2 = Vector2(cos(angle_right), sin(angle_right))
			var inner_r: Vector2 = center + dir_right * base_radius
			var rect_r := Rect2(Vector2(0.0, -w * 0.5), Vector2(bar_len, w))
			var poly_r := _rounded_rect_polygon(rect_r, r, false, round_top_only)
			var xf_r := Transform2D(angle_right, inner_r)
			_draw_transformed_poly(canvas, poly_r, xf_r, ray_color)
			var dir_left: Vector2 = Vector2(cos(angle_left), sin(angle_left))
			var inner_l: Vector2 = center + dir_left * base_radius
			var rect_l := Rect2(Vector2(0.0, -w * 0.5), Vector2(bar_len, w))
			var poly_l := _rounded_rect_polygon(rect_l, r, false, round_top_only)
			var xf_l := Transform2D(angle_left, inner_l)
			_draw_transformed_poly(canvas, poly_l, xf_l, ray_color)
		return
	for i in bars:
		var mag: float = _band_magnitude(spectrum, i, bars, frequency_shift, mirror_frequency_shift)
		var t: float = float(i) / float(max(bars - 1, 1))
		var strength: float = lerp(low_strength, high_strength, t)
		var bar_len: float = max(mag * 100.0 * strength, MIN_BAR_LEN)
		var angle: float = TAU * (float(i) + 0.5) / float(bars) + rotation_angle
		var dir: Vector2 = Vector2(cos(angle), sin(angle))
		var inner: Vector2 = center + dir * base_radius
		var rect := Rect2(Vector2(0.0, -w * 0.5), Vector2(bar_len, w))
		var poly := _rounded_rect_polygon(rect, r, false, round_top_only)
		var xf := Transform2D(angle, inner)
		_draw_transformed_poly(canvas, poly, xf, ray_color)

#=============================================================================#
static func draw_square_mode(canvas: CanvasItem, spectrum: AudioEffectSpectrumAnalyzerInstance, area: Vector2, bars: int, line_width: float = 3.0, base_radius: float = 0.0, low_strength: float = 1.0, high_strength: float = 1.0, rotation_angle: float = 0.0, ray_color: Color = Color.WHITE, corner_radius: float = 0.0, round_top_only: bool = true, mirrored: bool = false, frequency_shift: float = 0.0, mirror_frequency_shift: bool = false) -> void:
	bars = max(bars, 1)
	var center: Vector2 = area / 2.0
	var half: float = max(base_radius, 1.0)
	var w: float = line_width
	var r: float = min(corner_radius, w * 0.5)
	var rot := Transform2D(rotation_angle, Vector2.ZERO)
	var per_side: int = max(int(bars / 4.0), 1)
	if mirrored:
		for i in per_side:
			var mag: float = _band_magnitude(spectrum, i, bars, frequency_shift, mirror_frequency_shift)
			var t: float = float(i) / float(max(per_side - 1, 1))
			var strength: float = lerp(low_strength, high_strength, t)
			var bar_len: float = max(mag * 100.0 * strength, MIN_BAR_LEN)
			var frac: float = (float(i) + 0.5) / float(per_side)
			# Правая/левая
			_draw_ray(canvas, center, rot, Vector2(half, -half + frac * 2.0 * half), Vector2(1, 0), bar_len, w, r, round_top_only, ray_color)
			_draw_ray(canvas, center, rot, Vector2(-half, -half + frac * 2.0 * half), Vector2(-1, 0), bar_len, w, r, round_top_only, ray_color)
			# Верх/низ
			_draw_ray(canvas, center, rot, Vector2(-half + frac * 2.0 * half, -half), Vector2(0, -1), bar_len, w, r, round_top_only, ray_color)
			_draw_ray(canvas, center, rot, Vector2(-half + frac * 2.0 * half, half), Vector2(0, 1), bar_len, w, r, round_top_only, ray_color)
		return
	# Обычный режим: ровно per_side лучей на каждую сторону
	for side in 4:
		for i in per_side:
			var mag: float = _band_magnitude(spectrum, side * per_side + i, bars, frequency_shift, mirror_frequency_shift)
			var t: float = float(i) / float(max(per_side - 1, 1))
			var strength: float = lerp(low_strength, high_strength, t)
			var bar_len: float = max(mag * 100.0 * strength, MIN_BAR_LEN)
			var frac: float = (float(i) + 0.5) / float(per_side)
			var p: Vector2
			var normal: Vector2
			match side:
				0:
					p = Vector2(half, -half + frac * 2.0 * half)
					normal = Vector2(1, 0)
				1:
					p = Vector2(half - frac * 2.0 * half, half)
					normal = Vector2(0, 1)
				2:
					p = Vector2(-half, half - frac * 2.0 * half)
					normal = Vector2(-1, 0)
				_:
					p = Vector2(-half + frac * 2.0 * half, -half)
					normal = Vector2(0, -1)
			_draw_ray(canvas, center, rot, p, normal, bar_len, w, r, round_top_only, ray_color)

#=============================================================================#
static func draw_triangle_mode(canvas: CanvasItem, spectrum: AudioEffectSpectrumAnalyzerInstance, area: Vector2, bars: int, line_width: float = 3.0, base_radius: float = 0.0, low_strength: float = 1.0, high_strength: float = 1.0, rotation_angle: float = 0.0, ray_color: Color = Color.WHITE, corner_radius: float = 0.0, round_top_only: bool = true, mirrored: bool = false, frequency_shift: float = 0.0, mirror_frequency_shift: bool = false) -> void:
	bars = max(bars, 1)
	var center: Vector2 = area / 2.0
	var half: float = max(base_radius, 1.0)
	var w: float = line_width
	var r: float = min(corner_radius, w * 0.5)
	var rot := Transform2D(rotation_angle, Vector2.ZERO)
	var v0: Vector2 = Vector2(0.0, -half)
	var v1: Vector2 = Vector2(-half * 0.866025, half * 0.5)
	var v2: Vector2 = Vector2(half * 0.866025, half * 0.5)
	var verts: Array[Vector2] = [v0, v1, v2]
	var side_len: float = (v1 - v0).length()
	var total_len: float = side_len * 3.0
	if mirrored:
		var half_bars: int = max(int(bars / 2.0), 1)
		for i in half_bars:
			var mag: float = _band_magnitude(spectrum, i, half_bars, frequency_shift, mirror_frequency_shift)
			var t: float = float(i) / float(max(half_bars - 1, 1))
			var strength: float = lerp(low_strength, high_strength, t)
			var bar_len: float = max(mag * 100.0 * strength, MIN_BAR_LEN)
			var frac: float = (float(i) + 0.5) / float(half_bars)
			var right_len: float = side_len + side_len * 0.5
			var dist_r: float = frac * right_len
			var p_r: Vector2
			var n_r: Vector2
			if dist_r < side_len:
				p_r = v0 + (v2 - v0).normalized() * dist_r
				n_r = (v2 - v0).orthogonal().normalized()
				if n_r.dot(p_r) < 0.0:
					n_r = -n_r
			else:
				var mid: Vector2 = (v1 + v2) * 0.5
				p_r = v2 + (mid - v2).normalized() * (dist_r - side_len)
				n_r = Vector2(0, 1)
			var p_l: Vector2 = Vector2(-p_r.x, p_r.y)
			var n_l: Vector2 = Vector2(-n_r.x, n_r.y)
			_draw_ray(canvas, center, rot, p_r, n_r, bar_len, w, r, round_top_only, ray_color)
			_draw_ray(canvas, center, rot, p_l, n_l, bar_len, w, r, round_top_only, ray_color)
		return
	for i in bars:
		var mag: float = _band_magnitude(spectrum, i, bars, frequency_shift, mirror_frequency_shift)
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
		_draw_ray(canvas, center, rot, p, n, bar_len, w, r, round_top_only, ray_color)

#=============================================================================#
static func _draw_ray(canvas: CanvasItem, center: Vector2, rot: Transform2D, p: Vector2, normal: Vector2, bar_len: float, w: float, r: float, round_top_only: bool, color: Color) -> void:
	var world_p: Vector2 = center + rot * p
	var world_n: Vector2 = rot * normal
	var ang: float = world_n.angle()
	var rect := Rect2(Vector2(0.0, -w * 0.5), Vector2(bar_len, w))
	var poly := _rounded_rect_polygon(rect, r, false, round_top_only)
	var xf := Transform2D(ang, world_p)
	_draw_transformed_poly(canvas, poly, xf, color)

#=============================================================================#
static func _rounded_rect_polygon(rect: Rect2, radius: float, is_line_mode: bool, round_top_only: bool) -> PackedVector2Array:
	var points := PackedVector2Array()
	var x0: float = rect.position.x
	var y0: float = rect.position.y
	var x1: float = rect.position.x + rect.size.x
	var y1: float = rect.position.y + rect.size.y
	var max_r: float = min(rect.size.x, rect.size.y) * 0.5
	var r: float = min(radius, max_r)
	if r <= 0.001:
		points.append(Vector2(x0, y0))
		points.append(Vector2(x1, y0))
		points.append(Vector2(x1, y1))
		points.append(Vector2(x0, y1))
		return points

	var add_arc := func(center: Vector2, a0: float, a1: float) -> void:
		for k in range(CORNER_SEGMENTS + 1):
			var ang: float = lerp(a0, a1, float(k) / float(CORNER_SEGMENTS))
			points.append(center + Vector2(cos(ang), sin(ang)) * r)

	if is_line_mode:
		add_arc.call(Vector2(x0 + r, y0 + r), PI, PI * 1.5)
		add_arc.call(Vector2(x1 - r, y0 + r), PI * 1.5, TAU)
		if not round_top_only:
			add_arc.call(Vector2(x1 - r, y1 - r), 0.0, PI * 0.5)
			add_arc.call(Vector2(x0 + r, y1 - r), PI * 0.5, PI)
		else:
			points.append(Vector2(x1, y1))
			points.append(Vector2(x0, y1))
	else:
		if round_top_only:
			points.append(Vector2(x0, y0))
		else:
			add_arc.call(Vector2(x0 + r, y0 + r), PI, PI * 1.5)
		add_arc.call(Vector2(x1 - r, y0 + r), PI * 1.5, TAU)
		add_arc.call(Vector2(x1 - r, y1 - r), 0.0, PI * 0.5)
		if round_top_only:
			points.append(Vector2(x0, y1))
		else:
			add_arc.call(Vector2(x0 + r, y1 - r), PI * 0.5, PI)
	return points

#=============================================================================#
static func _draw_transformed_poly(canvas: CanvasItem, poly: PackedVector2Array, xf: Transform2D, color: Color) -> void:
	var transformed := PackedVector2Array()
	transformed.resize(poly.size())
	for j in poly.size():
		transformed[j] = xf * poly[j]
	canvas.draw_colored_polygon(transformed, color)

#=============================================================================#
