extends VBoxContainer

#=============================================================================#
@onready var slider_size: HSlider = $Values/HSlider
@onready var line_edit_size: LineEdit = $Values/LineEdit

@onready var visualizer: ColorRect = $"../../../../../../../Visualizer/Visualizer/Visualizer"

#=============================================================================#
const BASE_SIZE := 300.0

#=============================================================================#
var _center: float
var _updating: bool = false

#=============================================================================#
func _ready() -> void:
	_setup_slider()
	signal_conect()
	_sync_line_edit()
	_apply_size()

func _setup_slider() -> void:
	_center = (slider_size.min_value + slider_size.max_value) / 2.0
	slider_size.value = _center

func signal_conect():
	slider_size.value_changed.connect(_on_size_changed)
	line_edit_size.text_changed.connect(_on_text_changed)
	line_edit_size.text_submitted.connect(_on_text_submitted)
	line_edit_size.focus_exited.connect(_on_focus_exited)

#=============================================================================#
func _on_size_changed(_value: float) -> void:
	if _updating:
		return
	_apply_size()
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
func _apply_size() -> void:
	if visualizer == null:
		return
	var offset: float = slider_size.value - _center
	var target_size: float = max(BASE_SIZE + offset, 1.0)
	var scale_factor: float = target_size / BASE_SIZE
	visualizer.pivot_offset = visualizer.size / 2.0
	visualizer.scale = Vector2(scale_factor, scale_factor)

func _apply_from_line_edit() -> void:
	var offset: float = _parse_offset(line_edit_size.text)
	var value: float = clamp(_center + offset, slider_size.min_value, slider_size.max_value)
	_updating = true
	slider_size.value = value
	_updating = false
	_apply_size()

func _parse_offset(text: String) -> float:
	var t: String = text.strip_edges()
	if t == "" or t == "-" or t == "+":
		return slider_size.value - _center
	if t.is_valid_int():
		return float(int(t))
	if t.is_valid_float():
		return float(int(float(t)))
	return slider_size.value - _center

func _sync_line_edit() -> void:
	var offset: int = int(round(slider_size.value - _center))
	_updating = true
	line_edit_size.text = str(offset)
	_updating = false

#=============================================================================#
