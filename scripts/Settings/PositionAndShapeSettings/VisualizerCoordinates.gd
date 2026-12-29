extends VBoxContainer

#=============================================================================#
@onready var x_slider_coordinate: HSlider = $XCoordinate/Values/HSlider
@onready var x_line_edit: LineEdit = $XCoordinate/Values/LineEdit

@onready var y_slider_coordinate: HSlider = $YCoordinate/Values/HSlider
@onready var y_line_edit: LineEdit = $YCoordinate/Values/LineEdit

@onready var visualizer: ColorRect = $"../../../../../../../Visualizer/Visualizer/Visualizer"

#=============================================================================#
var _x_center: float
var _y_center: float
var _updating_x: bool = false
var _updating_y: bool = false

#=============================================================================#
func _ready() -> void:
	_setup_sliders()
	signal_conect()
	_apply_coordinates()
	_sync_line_edits()

func _setup_sliders() -> void:
	_x_center = (x_slider_coordinate.min_value + x_slider_coordinate.max_value) / 2.0
	_y_center = (y_slider_coordinate.min_value + y_slider_coordinate.max_value) / 2.0
	x_slider_coordinate.value = _x_center
	y_slider_coordinate.value = _y_center

func signal_conect():
	x_slider_coordinate.value_changed.connect(_on_x_changed)
	y_slider_coordinate.value_changed.connect(_on_y_changed)
	x_line_edit.text_changed.connect(_on_x_text_changed)
	y_line_edit.text_changed.connect(_on_y_text_changed)
	x_line_edit.text_submitted.connect(_on_x_text_submitted)
	y_line_edit.text_submitted.connect(_on_y_text_submitted)
	x_line_edit.focus_exited.connect(_on_x_focus_exited)
	y_line_edit.focus_exited.connect(_on_y_focus_exited)

#=============================================================================#
func _on_x_changed(_value: float) -> void:
	if _updating_x:
		return
	_apply_coordinates()
	_sync_x_line_edit()

func _on_y_changed(_value: float) -> void:
	if _updating_y:
		return
	_apply_coordinates()
	_sync_y_line_edit()

#=============================================================================#
func _on_x_text_changed(_text: String) -> void:
	if _updating_x:
		return
	_apply_x_from_line_edit()

func _on_y_text_changed(_text: String) -> void:
	if _updating_y:
		return
	_apply_y_from_line_edit()

func _on_x_text_submitted(_text: String) -> void:
	_apply_x_from_line_edit()

func _on_y_text_submitted(_text: String) -> void:
	_apply_y_from_line_edit()

func _on_x_focus_exited() -> void:
	_apply_x_from_line_edit()
	_sync_x_line_edit()

func _on_y_focus_exited() -> void:
	_apply_y_from_line_edit()
	_sync_y_line_edit()

#=============================================================================#
func _apply_x_from_line_edit() -> void:
	var offset: float = _parse_offset(x_line_edit.text, x_slider_coordinate, _x_center)
	var value: float = clamp(_x_center + offset, x_slider_coordinate.min_value, x_slider_coordinate.max_value)
	_updating_x = true
	x_slider_coordinate.value = value
	_updating_x = false
	_apply_coordinates()

func _apply_y_from_line_edit() -> void:
	var offset: float = _parse_offset(y_line_edit.text, y_slider_coordinate, _y_center)
	var value: float = clamp(_y_center + offset, y_slider_coordinate.min_value, y_slider_coordinate.max_value)
	_updating_y = true
	y_slider_coordinate.value = value
	_updating_y = false
	_apply_coordinates()

#=============================================================================#
func _parse_offset(text: String, slider: HSlider, center: float) -> float:
	var t: String = text.strip_edges()
	if t == "" or t == "-" or t == "+":
		return slider.value - center
	if t.is_valid_int():
		return float(int(t))
	if t.is_valid_float():
		return float(int(float(t)))
	return slider.value - center

func _sync_line_edits() -> void:
	_sync_x_line_edit()
	_sync_y_line_edit()

func _sync_x_line_edit() -> void:
	var offset: int = int(round(x_slider_coordinate.value - _x_center))
	_updating_x = true
	x_line_edit.text = str(offset)
	_updating_x = false

func _sync_y_line_edit() -> void:
	var offset: int = int(round(y_slider_coordinate.value - _y_center))
	_updating_y = true
	y_line_edit.text = str(offset)
	_updating_y = false

#=============================================================================#
func _apply_coordinates() -> void:
	if visualizer == null:
		return
	var offset := Vector2(
		x_slider_coordinate.value - _x_center,
		y_slider_coordinate.value - _y_center
	)
	visualizer.position = offset

#=============================================================================#
