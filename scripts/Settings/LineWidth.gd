extends VBoxContainer

#=============================================================================#
@onready var slider_line_width: HSlider = $HSlider
@onready var visualizer: ColorRect = $"../../../../../VBoxContainer/Visualizer/Visualizer"

#=============================================================================#
func _ready() -> void:
	slider_line_width.value_changed.connect(_on_value_changed)
	_on_value_changed(slider_line_width.value)

#=============================================================================#
func _on_value_changed(value: float) -> void:
	if visualizer == null:
		return
	visualizer.line_width = value

#=============================================================================#
