class_name VisualizerDraw
extends RefCounted

#=============================================================================#
const FREQ_MIN := 50.0
const FREQ_MAX := 16000.0
const MIN_BAR_LEN := 2.0

#=============================================================================#
static func draw_line_mode(canvas: CanvasItem, spectrum: AudioEffectSpectrumAnalyzerInstance, area: Vector2, bars: int, line_width: float = 3.0, low_strength: float = 1.0, high_strength: float = 1.0, rotation_angle: float = 0.0) -> void:
	bars = max(bars, 1)
	var viz_w: float = min(area.x, 800.0)
	var viz_h: float = min(area.y, 300.0)
	var origin_x: float = (area.x - viz_w) / 2.0
	var origin_y: float = (area.y - viz_h) / 2.0
	var bar_w: float = viz_w / float(bars)
	# Точка вращения — центр нижней границы визуализатора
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
		# Поворот столбика вокруг pivot
		canvas.draw_set_transform(pivot, rotation_angle, Vector2.ONE)
		canvas.draw_rect(Rect2(Vector2(x, y) - pivot, Vector2(w, bar_h)), Color(1.0, 1.0, 1.0, 1.0))
		canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

#=============================================================================#
static func draw_circle_mode(canvas: CanvasItem, spectrum: AudioEffectSpectrumAnalyzerInstance, area: Vector2, bars: int, line_width: float = 3.0, base_radius: float = 0.0, low_strength: float = 1.0, high_strength: float = 1.0, rotation_angle: float = 0.0) -> void:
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
		canvas.draw_line(inner, outer, Color(1.0, 1.0, 1.0, 1.0), line_width)

#=============================================================================#
