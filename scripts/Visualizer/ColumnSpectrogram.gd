extends ColorRect

var spectrum: AudioEffectSpectrumAnalyzerInstance

const BARS := 32
const FREQ_MIN := 20.0
const FREQ_MAX := 20000.0
const BUS_NAME := "Audio"

func _ready() -> void:
	call_deferred("_init_spectrum")

func _init_spectrum() -> void:
	_connect_player_to_bus()
	_setup_spectrum()

func _connect_player_to_bus() -> void:
	var players := get_tree().get_nodes_in_group("audio_player")
	if players.is_empty():
		push_warning("AudioStreamPlayer не найден в группе 'audio_player'")
		return
	if AudioServer.get_bus_index(BUS_NAME) == -1:
		push_error("Шина '%s' не найдена" % BUS_NAME)
		return
	for p in players:
		if p is AudioStreamPlayer:
			p.bus = BUS_NAME

func _setup_spectrum() -> void:
	var bus_idx: int = AudioServer.get_bus_index(BUS_NAME)
	if bus_idx == -1:
		push_error("Шина '%s' не найдена" % BUS_NAME)
		return
	var effect_idx: int = -1
	for i in AudioServer.get_bus_effect_count(bus_idx):
		var eff: AudioEffect = AudioServer.get_bus_effect(bus_idx, i)
		if eff is AudioEffectSpectrumAnalyzer:
			effect_idx = i
			break
	if effect_idx == -1:
		push_error("На шине '%s' нет AudioEffectSpectrumAnalyzer" % BUS_NAME)
		return
	spectrum = AudioServer.get_bus_effect_instance(bus_idx, effect_idx)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if not spectrum:
		return
	var w: float = size.x
	var h: float = size.y
	var viz_w: float = min(w, 800.0)
	var viz_h: float = min(h, 300.0)
	var origin_x: float = (w - viz_w) / 2.0
	var origin_y: float = (h - viz_h) / 2.0
	var bar_w: float = viz_w / BARS
	for i in BARS:
		var f0: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, float(i) / BARS)
		var f1: float = FREQ_MIN * pow(FREQ_MAX / FREQ_MIN, float(i + 1) / BARS)
		var mag: float = spectrum.get_magnitude_for_frequency_range(f0, f1).length()
		var bar_h: float = clamp(mag * 100.0, 1.0, viz_h)
		var x: float = origin_x + i * bar_w
		var y: float = origin_y + viz_h - bar_h
		draw_rect(Rect2(x, y, bar_w - 2.0, bar_h), Color.CYAN)
