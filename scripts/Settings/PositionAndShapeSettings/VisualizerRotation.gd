extends VBoxContainer

#=============================================================================#
@onready var slider_rotation: HSlider = $HSlider
@onready var visualizer: ColorRect = $"../../../../../../../Visualizer/Visualizer/Visualizer"

#=============================================================================#
var _center: float

#=============================================================================#
func _ready() -> void:
	_center = (slider_rotation.min_value + slider_rotation.max_value) / 2.0
	slider_rotation.value_changed.connect(_on_value_changed)
	_on_value_changed(slider_rotation.value)

#=============================================================================#
func _on_value_changed(value: float) -> void:
	if visualizer == null:
		return
	var offset: float = value - _center
	visualizer.rotation_angle = deg_to_rad(offset)

#=============================================================================#
