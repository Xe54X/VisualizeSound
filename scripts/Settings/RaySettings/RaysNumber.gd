extends VBoxContainer

#=============================================================================#
@onready var slider_number_rays: HSlider = $Values/HSlider
@onready var line_edit_number_rays: LineEdit = $Values/LineEdit

@onready var visualizer: ColorRect = $"../../../../../../../Visualizer/Visualizer/Visualizer"

#=============================================================================#
var _updating: bool = false

#=============================================================================#
func _ready() -> void:
	slider_number_rays.value_changed.connect(_on_value_changed)
	line_edit_number_rays.text_changed.connect(_on_text_changed)
	line_edit_number_rays.text_submitted.connect(_on_text_submitted)
	line_edit_number_rays.focus_exited.connect(_on_focus_exited)
	_sync_line_edit()
	_on_value_changed(slider_number_rays.value)

#=============================================================================#
func _on_value_changed(_value: float) -> void:
	if _updating:
		return
	if visualizer == null:
		return
	visualizer.number_of_lines = int(slider_number_rays.value)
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
func _apply_from_line_edit() -> void:
	var v: float = _parse_value(line_edit_number_rays.text)
	var value: float = clamp(v, slider_number_rays.min_value, slider_number_rays.max_value)
	_updating = true
	slider_number_rays.value = value
	_updating = false
	if visualizer != null:
		visualizer.number_of_lines = int(slider_number_rays.value)

func _parse_value(text: String) -> float:
	var t: String = text.strip_edges()
	if t == "" or t == "-" or t == "+":
		return slider_number_rays.value
	if t.is_valid_int():
		return float(int(t))
	if t.is_valid_float():
		return float(int(float(t)))
	return slider_number_rays.value

func _sync_line_edit() -> void:
	var v: int = int(round(slider_number_rays.value))
	_updating = true
	line_edit_number_rays.text = str(v)
	_updating = false

#=============================================================================#
