extends ColorRect

#=============================================================================#
const BUS_NAME := "Audio"

#=============================================================================#
enum Mode { LINE, CIRCLE, SQUARE, TRIANGLE }

#=============================================================================#
var spectrum: AudioEffectSpectrumAnalyzerInstance
var mode: Mode = Mode.LINE

var number_of_lines: int = 32:
	set(value):
		number_of_lines = max(value, 1)
		queue_redraw()

var line_width: float = 3.0:
	set(value):
		line_width = max(value, 1.0)
		queue_redraw()

var circle_radius: float = 1.0:
	set(value):
		circle_radius = max(value, 1.0)
		queue_redraw()

var low_strength: float = 1.0:
	set(value):
		low_strength = value
		queue_redraw()

var high_strength: float = 1.0:
	set(value):
		high_strength = value
		queue_redraw()

var rotation_angle: float = 0.0:
	set(value):
		rotation_angle = value
		queue_redraw()

var ray_color: Color = Color.WHITE:
	set(value):
		ray_color = value
		queue_redraw()

var corner_radius: float = 0.0:
	set(value):
		corner_radius = max(value, 0.0)
		queue_redraw()

var round_top_only: bool = true:
	set(value):
		round_top_only = value
		queue_redraw()

var mirrored: bool = false:
	set(value):
		mirrored = value
		queue_redraw()

var frequency_shift: float = 0.0:
	set(value):
		frequency_shift = value
		queue_redraw()

#=============================================================================#
func _ready() -> void:
	call_deferred("_init_spectrum")

#=============================================================================#
func _init_spectrum() -> void:
	_connect_player_to_bus()
	_setup_spectrum()

#=============================================================================#
func _connect_player_to_bus() -> void:
	var players := get_tree().get_nodes_in_group("audio_player")
	if players.is_empty():
		return
	if AudioServer.get_bus_index(BUS_NAME) == -1:
		return
	for p in players:
		if p is AudioStreamPlayer:
			p.bus = BUS_NAME

#=============================================================================#
func _setup_spectrum() -> void:
	var bus_idx: int = AudioServer.get_bus_index(BUS_NAME)
	if bus_idx == -1:
		return
	var effect_idx: int = -1
	for i in AudioServer.get_bus_effect_count(bus_idx):
		var eff: AudioEffect = AudioServer.get_bus_effect(bus_idx, i)
		if eff is AudioEffectSpectrumAnalyzer:
			effect_idx = i
			break
	if effect_idx == -1:
		return
	spectrum = AudioServer.get_bus_effect_instance(bus_idx, effect_idx)

#=============================================================================#
func set_mode(new_mode: Mode) -> void:
	mode = new_mode
	queue_redraw()

#=============================================================================#
func _process(_delta: float) -> void:
	pivot_offset = size / 2.0
	queue_redraw()

#=============================================================================#
func _draw() -> void:
	if not spectrum:
		return
	match mode:
		Mode.LINE:
			VisualizerDraw.draw_line_mode(self, spectrum, size, number_of_lines, line_width, low_strength, high_strength, rotation_angle, ray_color, corner_radius, round_top_only, mirrored, frequency_shift)
		Mode.CIRCLE:
			VisualizerDraw.draw_circle_mode(self, spectrum, size, number_of_lines, line_width, circle_radius, low_strength, high_strength, rotation_angle, ray_color, corner_radius, round_top_only, mirrored, frequency_shift)
		Mode.SQUARE:
			VisualizerDraw.draw_square_mode(self, spectrum, size, number_of_lines, line_width, circle_radius, low_strength, high_strength, rotation_angle, ray_color, corner_radius, round_top_only, mirrored, frequency_shift)
		Mode.TRIANGLE:
			VisualizerDraw.draw_triangle_mode(self, spectrum, size, number_of_lines, line_width, circle_radius, low_strength, high_strength, rotation_angle, ray_color, corner_radius, round_top_only, mirrored, frequency_shift)

#=============================================================================#
