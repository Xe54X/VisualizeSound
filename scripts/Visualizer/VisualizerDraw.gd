class_name VisualizerDraw
extends RefCounted

#=============================================================================#
const BARS := 32
const FREQ_MIN := 20.0
const FREQ_MAX := 20000.0

#=============================================================================#
static func draw_line_mode(canvas: CanvasItem, spectrum: AudioEffectSpectrumAnalyzerInstance, area: Vector2, line_width: float = 3.0) -> void:
	var viz_w: float = min(area.x, 800.0)
	var viz_h: float = min(area.y, 300.0)
	var origin_x: float = (area.x - viz_w) / 2.0
	var origin_y: float = (area.y - viz_h) / 2.0
	var bar_w: float = viz_w / BARS
	for i in BARS:
		var f0: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, float(i) / BARS)
		var f1: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, float(i + 1) / BARS)
		var mag: float = spectrum.get_magnitude_for_frequency_range(f0, f1).length()
		var bar_h: float = clamp(mag * 100.0, 1.0, viz_h)
		var x: float = origin_x + i * bar_w
		var y: float = origin_y + viz_h - bar_h
		# В линейном режиме толщина — это ширина столбика (ограничена шагом)
		var w: float = clamp(line_width, 1.0, bar_w)
		canvas.draw_rect(Rect2(x, y, w, bar_h), Color(1.0, 1.0, 1.0, 1.0))

#=============================================================================#
static func draw_circle_mode(canvas: CanvasItem, spectrum: AudioEffectSpectrumAnalyzerInstance, area: Vector2, line_width: float = 3.0) -> void:
	var center: Vector2 = area / 2.0
	var base_radius: float = min(area.x, area.y) * 0.25
	var max_bar_len: float = min(area.x, area.y) * 0.35
	for i in BARS:
		var f0: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, float(i) / BARS)
		var f1: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, float(i + 1) / BARS)
		var mag: float = spectrum.get_magnitude_for_frequency_range(f0, f1).length()
		var bar_len: float = clamp(mag * 100.0, 1.0, max_bar_len)
		var angle: float = TAU * float(i) / BARS
		var dir: Vector2 = Vector2(cos(angle), sin(angle))
		var inner: Vector2 = center + dir * base_radius
		var outer: Vector2 = center + dir * (base_radius + bar_len)
		canvas.draw_line(inner, outer, Color(1.0, 1.0, 1.0, 1.0), line_width)

#=============================================================================#
