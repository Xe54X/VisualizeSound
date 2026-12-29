extends VBoxContainer

#=============================================================================#
@onready var slider_rotation: HSlider = $Values/HSlider
@onready var line_edit_rotation: LineEdit = $Values/LineEdit

@onready var visualizer: ColorRect = $"../../../../../../../Visualizer/Visualizer/Visualizer"

#=============================================================================#
var _center: float
var _updating: bool = false

#=============================================================================#
func _ready() -> void:
	_center = (slider_rotation.min_value + slider_rotation.max_value) / 2.0
	slider_rotation.value_changed.connect(_on_value_changed)
	line_edit_rotation.text_changed.connect(_on_text_changed)
	line_edit_rotation.text_submitted.connect(_on_text_submitted)
	line_edit_rotation.focus_exited.connect(_on_focus_exited)
	_sync_line_edit()
	_on_value_changed(slider_rotation.value)

#=============================================================================#
func _on_value_changed(_value: float) -> void:
	if _updating:
		return
	_apply_rotation()
	_sync_line_edit()

func _on_text_changed(_text: String) -> void:
	if _updating:
		return
	_apply_from_line_edit()

func _on_text_submitted(_text: String) -> void:
	_apply_from_line_edit()

func _on_focus_exited() -> void:
	_apply_from_line_edit()
	_sync_line_edit()

#=============================================================================#
func _apply_rotation() -> void:
	if visualizer == null:
		return
	var offset: float = slider_rotation.value - _center
	visualizer.rotation_angle = deg_to_rad(offset)

func _apply_from_line_edit() -> void:
	var offset: float = _parse_offset(line_edit_rotation.text)
	var value: float = clamp(_center + offset, slider_rotation.min_value, slider_rotation.max_value)
	_updating = true
	slider_rotation.value = value
	_updating = false
	_apply_rotation()

func _parse_offset(text: String) -> float:
	var t: String = text.strip_edges()
	if t == "" or t == "-" or t == "+":
		return slider_rotation.value - _center
	if t.is_valid_int():
		return float(int(t))
	if t.is_valid_float():
		return float(int(float(t)))
	return slider_rotation.value - _center

func _sync_line_edit() -> void:
	var offset: int = int(round(slider_rotation.value - _center))
	_updating = true
	line_edit_rotation.text = str(offset)
	_updating = false

#=============================================================================#
