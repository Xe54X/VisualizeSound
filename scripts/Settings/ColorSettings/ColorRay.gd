extends VBoxContainer

#=============================================================================#
@onready var color_picker: ColorPicker = $ColorPicker
@onready var visualizer: ColorRect = $"../../../../../../VBoxContainer/Visualizer/Visualizer"

#=============================================================================#
func _ready() -> void:
	color_picker.color_changed.connect(_on_color_changed)
	_on_color_changed(color_picker.color)

#=============================================================================#
func _on_color_changed(color: Color) -> void:
	if visualizer == null:
		return
	visualizer.ray_color = color

#=============================================================================#
