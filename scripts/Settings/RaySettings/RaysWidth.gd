extends VBoxContainer

#=============================================================================#
@onready var slider_width_rays: HSlider = $HSlider
@onready var visualizer: ColorRect = $"../../../../../../VBoxContainer/Visualizer/Visualizer"

#=============================================================================#
func _ready() -> void:
	slider_width_rays.value_changed.connect(_on_value_changed)
	_on_value_changed(slider_width_rays.value)

#=============================================================================#
func _on_value_changed(value: float) -> void:
	if visualizer == null:
		return
	visualizer.line_width = value

#=============================================================================#
