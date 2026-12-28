extends VBoxContainer

#=============================================================================#
@onready var slider_low_frequencies: HSlider = $LowFrequencies/HSlider
@onready var slider_high_frequencies: HSlider = $HighFrequencies/HSlider
@onready var slider_shift_frequencies: HSlider = $ShiftFrequencies/ShiftFrequencies/HSlider
@onready var check_buttonshift_frequencies: CheckButton = $ShiftFrequencies/ButtonShiftFrequencies/CheckButton

@onready var visualizer: ColorRect = $"../../../../../../../Visualizer/Visualizer/Visualizer"

#=============================================================================#
const LOW_POWER := 1.3
const HIGH_POWER := 0.7
const LOW_MULT := 0.5
const HIGH_MULT := 1.0

#=============================================================================#
func _ready() -> void:
	slider_low_frequencies.value_changed.connect(_on_low_changed)
	slider_high_frequencies.value_changed.connect(_on_high_changed)
	slider_shift_frequencies.value_changed.connect(_on_shift_changed)
	_on_low_changed(slider_low_frequencies.value)
	_on_high_changed(slider_high_frequencies.value)
	_on_shift_changed(slider_shift_frequencies.value)

#=============================================================================#
func _on_low_changed(value: float) -> void:
	if visualizer == null:
		return
	var adjusted: float = pow(max(value, 0.001), LOW_POWER) * LOW_MULT
	visualizer.low_strength = adjusted

func _on_high_changed(value: float) -> void:
	if visualizer == null:
		return
	var adjusted: float = pow(max(value, 0.001), HIGH_POWER) * HIGH_MULT
	visualizer.high_strength = adjusted

func _on_shift_changed(value: float) -> void:
	if visualizer == null:
		return
	var log_range: float = log(16000.0 / 50.0) / log(2.0)
	var normalized: float = value / 100.0
	visualizer.frequency_shift = normalized * log_range * 12.0

#=============================================================================#
