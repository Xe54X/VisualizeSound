extends VBoxContainer

#=============================================================================#
@onready var color_picker: ColorPicker = $ColorPicker
@onready var bg_visualizer: Panel = $"../../../../../../VBoxContainer/Visualizer"

#=============================================================================#
func _ready() -> void:
	color_picker.color_changed.connect(_on_color_changed)
	_on_color_changed(color_picker.color)

#=============================================================================#
func _on_color_changed(color: Color) -> void:
	if bg_visualizer == null:
		return
	_apply_panel_color(bg_visualizer, color)

func _apply_panel_color(panel: Panel, color: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	panel.add_theme_stylebox_override("panel", sb)

#=============================================================================#
