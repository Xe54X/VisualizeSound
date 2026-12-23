extends VBoxContainer

#=============================================================================#
@onready var x_coordinate: HSlider = $XCoordinate/HSlider
@onready var y_coordinate: HSlider = $YCoordinate/HSlider
@onready var visualizer: ColorRect = $"../../../../../../VBoxContainer/Visualizer/Visualizer"

#=============================================================================#
var _x_center: float
var _y_center: float

#=============================================================================#
func _ready() -> void:
	_setup_sliders()
	signal_conect()
	_apply_coordinates()

func _setup_sliders() -> void:
	_x_center = (x_coordinate.min_value + x_coordinate.max_value) / 2.0
	_y_center = (y_coordinate.min_value + y_coordinate.max_value) / 2.0
	x_coordinate.value = _x_center
	y_coordinate.value = _y_center

func signal_conect():
	x_coordinate.value_changed.connect(_on_x_changed)
	y_coordinate.value_changed.connect(_on_y_changed)

#=============================================================================#
func _on_x_changed(_value: float) -> void:
	_apply_coordinates()

func _on_y_changed(_value: float) -> void:
	_apply_coordinates()

#=============================================================================#
func _apply_coordinates() -> void:
	if visualizer == null:
		return
	var offset := Vector2(
		x_coordinate.value - _x_center,
		y_coordinate.value - _y_center
	)
	visualizer.position = offset

#=============================================================================#
