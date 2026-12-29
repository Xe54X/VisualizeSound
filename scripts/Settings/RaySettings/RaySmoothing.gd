extends VBoxContainer

#=============================================================================#
@onready var slider_smoothing: HSlider = $Smoothing/Values/HSlider
@onready var line_edit_smoothing: LineEdit = $Smoothing/Values/LineEdit
@onready var check_button_smoothing: CheckButton = $TipSmoothing/CheckButton
@onready var visualizer: ColorRect = $"../../../../../../../Visualizer/Visualizer/Visualizer"

#=============================================================================#
const CORNER_SCALE := 3.0

#=============================================================================#
var _updating: bool = false

#=============================================================================#
func _ready() -> void:
	slider_smoothing.value_changed.connect(_on_value_changed)
	line_edit_smoothing.text_changed.connect(_on_text_changed)
	line_edit_smoothing.text_submitted.connect(_on_text_submitted)
	line_edit_smoothing.focus_exited.connect(_on_focus_exited)
	check_button_smoothing.toggled.connect(_on_top_only_toggled)
	_sync_line_edit()
	_on_value_changed(slider_smoothing.value)
	_on_top_only_toggled(check_button_smoothing.button_pressed)

#=============================================================================#
func _on_value_changed(_value: float) -> void:
	if _updating:
		return
	if visualizer == null:
		return
	visualizer.corner_radius = slider_smoothing.value * CORNER_SCALE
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
	var v: float = _parse_value(line_edit_smoothing.text)
	var value: float = clamp(v, slider_smoothing.min_value, slider_smoothing.max_value)
	_updating = true
	slider_smoothing.value = value
	_updating = false
	if visualizer != null:
		visualizer.corner_radius = slider_smoothing.value * CORNER_SCALE

func _parse_value(text: String) -> float:
	var t: String = text.strip_edges()
	if t == "" or t == "-" or t == "+":
		return slider_smoothing.value
	if t.is_valid_int():
		return float(int(t))
	if t.is_valid_float():
		return float(int(float(t)))
	return slider_smoothing.value

func _sync_line_edit() -> void:
	var v: int = int(round(slider_smoothing.value))
	_updating = true
	line_edit_smoothing.text = str(v)
	_updating = false

#=============================================================================#
func _on_top_only_toggled(pressed: bool) -> void:
	if visualizer == null:
		return
	visualizer.round_top_only = not pressed

#=============================================================================#
