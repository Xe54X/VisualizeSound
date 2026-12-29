extends VBoxContainer

#=============================================================================#
@onready var slider_low_frequencies: HSlider = $LowFrequencies/Values/HSlider
@onready var line_edit_low_frequencies: LineEdit = $LowFrequencies/Values/LineEdit

@onready var slider_high_frequencies: HSlider = $HighFrequencies/Values/HSlider
@onready var line_edit_high_frequencies: LineEdit = $HighFrequencies/Values/LineEdit

@onready var visualizer: ColorRect = $"../../../../../../../Visualizer/Visualizer/Visualizer"

#=============================================================================#
const LOW_POWER := 1.3
const HIGH_POWER := 0.7
const LOW_MULT := 0.5
const HIGH_MULT := 1.0

#=============================================================================#
var _updating_low: bool = false
var _updating_high: bool = false

#=============================================================================#
func _ready() -> void:
	slider_low_frequencies.value_changed.connect(_on_low_changed)
	slider_high_frequencies.value_changed.connect(_on_high_changed)
	line_edit_low_frequencies.text_changed.connect(_on_low_text_changed)
	line_edit_high_frequencies.text_changed.connect(_on_high_text_changed)
	line_edit_low_frequencies.text_submitted.connect(_on_low_text_submitted)
	line_edit_high_frequencies.text_submitted.connect(_on_high_text_submitted)
	line_edit_low_frequencies.focus_exited.connect(_on_low_focus_exited)
	line_edit_high_frequencies.focus_exited.connect(_on_high_focus_exited)
	_sync_low_line_edit()
	_sync_high_line_edit()
	_on_low_changed(slider_low_frequencies.value)
	_on_high_changed(slider_high_frequencies.value)

#=============================================================================#
func _on_low_changed(_value: float) -> void:
	if _updating_low:
		return
	if visualizer == null:
		return
	var value: float = slider_low_frequencies.value
	var adjusted: float = pow(max(value, 0.001), LOW_POWER) * LOW_MULT
	visualizer.low_strength = adjusted
	_sync_low_line_edit()

func _on_high_changed(_value: float) -> void:
	if _updating_high:
		return
	if visualizer == null:
		return
	var value: float = slider_high_frequencies.value
	var adjusted: float = pow(max(value, 0.001), HIGH_POWER) * HIGH_MULT
	visualizer.high_strength = adjusted
	_sync_high_line_edit()

#=============================================================================#
func _on_low_text_changed(_text: String) -> void:
	if _updating_low:
		return
	_apply_low_from_line_edit()

func _on_high_text_changed(_text: String) -> void:
	if _updating_high:
		return
	_apply_high_from_line_edit()

func _on_low_text_submitted(_text: String) -> void:
	_apply_low_from_line_edit()

func _on_high_text_submitted(_text: String) -> void:
	_apply_high_from_line_edit()

func _on_low_focus_exited() -> void:
	_apply_low_from_line_edit()
	_sync_low_line_edit()

func _on_high_focus_exited() -> void:
	_apply_high_from_line_edit()
	_sync_high_line_edit()

#=============================================================================#
func _apply_low_from_line_edit() -> void:
	var v: float = _parse_value(line_edit_low_frequencies.text, slider_low_frequencies)
	var value: float = clamp(v, slider_low_frequencies.min_value, slider_low_frequencies.max_value)
	_updating_low = true
	slider_low_frequencies.value = value
	_updating_low = false
	if visualizer != null:
		var adjusted: float = pow(max(slider_low_frequencies.value, 0.001), LOW_POWER) * LOW_MULT
		visualizer.low_strength = adjusted

func _apply_high_from_line_edit() -> void:
	var v: float = _parse_value(line_edit_high_frequencies.text, slider_high_frequencies)
	var value: float = clamp(v, slider_high_frequencies.min_value, slider_high_frequencies.max_value)
	_updating_high = true
	slider_high_frequencies.value = value
	_updating_high = false
	if visualizer != null:
		var adjusted: float = pow(max(slider_high_frequencies.value, 0.001), HIGH_POWER) * HIGH_MULT
		visualizer.high_strength = adjusted

#=============================================================================#
func _parse_value(text: String, slider: HSlider) -> float:
	var t: String = text.strip_edges()
	if t == "" or t == "-" or t == "+":
		return slider.value
	if t.is_valid_int():
		return float(int(t))
	if t.is_valid_float():
		return float(int(float(t)))
	return slider.value

func _sync_low_line_edit() -> void:
	var v: int = int(round(slider_low_frequencies.value))
	_updating_low = true
	line_edit_low_frequencies.text = str(v)
	_updating_low = false

func _sync_high_line_edit() -> void:
	var v: int = int(round(slider_high_frequencies.value))
	_updating_high = true
	line_edit_high_frequencies.text = str(v)
	_updating_high = false

#=============================================================================#
