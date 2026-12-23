extends VBoxContainer

#=============================================================================#
@onready var slider_circle_radius: HSlider = $HSlider
@onready var visualizer: ColorRect = $"../../../../../../VBoxContainer/Visualizer/Visualizer"

#=============================================================================#
func _ready() -> void:
	slider_circle_radius.value_changed.connect(_on_value_changed)
	_on_value_changed(slider_circle_radius.value)

#=============================================================================#
func _on_value_changed(value: float) -> void:
	if visualizer == null:
		return
	visualizer.circle_radius = value

#=============================================================================#
