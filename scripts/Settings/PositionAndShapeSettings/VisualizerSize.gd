extends VBoxContainer

#=============================================================================#
@onready var slider_size: HSlider = $HSlider
@onready var visualizer: ColorRect = $"../../../../../../VBoxContainer/Visualizer/Visualizer"

#=============================================================================#
const BASE_SIZE := 300.0

#=============================================================================#
var _center: float

#=============================================================================#
func _ready() -> void:
	_setup_slider()
	signal_conect()
	_apply_size()

func _setup_slider() -> void:
	_center = (slider_size.min_value + slider_size.max_value) / 2.0
	slider_size.value = _center

func signal_conect():
	slider_size.value_changed.connect(_on_size_changed)

#=============================================================================#
func _on_size_changed(_value: float) -> void:
	_apply_size()

#=============================================================================#
func _apply_size() -> void:
	if visualizer == null:
		return
	var offset: float = slider_size.value - _center
	var target_size: float = max(BASE_SIZE + offset, 1.0)
	var scale_factor: float = target_size / BASE_SIZE
	visualizer.pivot_offset = visualizer.size / 2.0
	visualizer.scale = Vector2(scale_factor, scale_factor)

#=============================================================================#
