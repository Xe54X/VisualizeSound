extends VBoxContainer

#=============================================================================#
@onready var slider_smoothing: HSlider = $Smoothing/HSlider
@onready var check_button_smoothing: CheckButton = $TipSmoothing/CheckButton
@onready var visualizer: ColorRect = $"../../../../../../../Visualizer/Visualizer/Visualizer"

#=============================================================================#
const CORNER_SCALE := 3.0

#=============================================================================#
func _ready() -> void:
	slider_smoothing.value_changed.connect(_on_value_changed)
	check_button_smoothing.toggled.connect(_on_top_only_toggled)
	_on_value_changed(slider_smoothing.value)
	_on_top_only_toggled(check_button_smoothing.button_pressed)

#=============================================================================#
func _on_value_changed(value: float) -> void:
	if visualizer == null:
		return
	visualizer.corner_radius = value * CORNER_SCALE

func _on_top_only_toggled(pressed: bool) -> void:
	if visualizer == null:
		return
	visualizer.round_top_only = not pressed

#=============================================================================#
