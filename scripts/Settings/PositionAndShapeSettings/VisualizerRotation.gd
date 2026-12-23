extends VBoxContainer

#=============================================================================#
@onready var slider_rotation: HSlider = $HSlider
@onready var visualizer: ColorRect = $"../../../../../../VBoxContainer/Visualizer/Visualizer"

#=============================================================================#
func _ready() -> void:
	slider_rotation.value_changed.connect(_on_value_changed)
	_on_value_changed(slider_rotation.value)

#=============================================================================#
func _on_value_changed(value: float) -> void:
	if visualizer == null:
		return
	# Ползунок в градусах => переводим в радианы
	visualizer.rotation_angle = deg_to_rad(value)

#=============================================================================#
