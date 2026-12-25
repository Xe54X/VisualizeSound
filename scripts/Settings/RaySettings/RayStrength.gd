extends VBoxContainer

#=============================================================================#
@onready var slider_low_frequencies: HSlider = $LowFrequencies/HSlider
@onready var slider_high_frequencies: HSlider = $HighFrequencies/HSlider
@onready var visualizer: ColorRect = $"../../../../../../VBoxContainer/Visualizer/Visualizer"

#=============================================================================#
const LOW_POWER := 1.3
const HIGH_POWER := 0.7
const LOW_MULT := 0.5
const HIGH_MULT := 2.0

#=============================================================================#
func _ready() -> void:
	slider_low_frequencies.value_changed.connect(_on_low_changed)
	slider_high_frequencies.value_changed.connect(_on_high_changed)
	_on_low_changed(slider_low_frequencies.value)
	_on_high_changed(slider_high_frequencies.value)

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

#=============================================================================#
