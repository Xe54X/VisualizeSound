extends VBoxContainer

#=============================================================================#
@onready var slider_number_rays: HSlider = $HSlider
@onready var visualizer: ColorRect = $"../../../../../../VBoxContainer/Visualizer/Visualizer"

#=============================================================================#
func _ready() -> void:
	slider_number_rays.value_changed.connect(_on_value_changed)
	_on_value_changed(slider_number_rays.value)

#=============================================================================#
func _on_value_changed(value: float) -> void:
	if visualizer == null:
		return
	visualizer.number_of_lines = int(value)

#=============================================================================#
