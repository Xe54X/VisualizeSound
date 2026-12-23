extends HBoxContainer

#=============================================================================#
@onready var button_line: Button = $Line
@onready var button_circle: Button = $Circle
@onready var visualizer: ColorRect = $"../../../../../VBoxContainer/Visualizer/Visualizer"
@onready var circle_radius: VBoxContainer = $"../CircleRadius"
@onready var line_6: HSeparator = $"../Line6"

#=============================================================================#
func _ready() -> void:
	signal_conect()
	_apply_mode("line")

func signal_conect():
	button_line.pressed.connect(_on_line_pressed)
	button_circle.pressed.connect(_on_circle_pressed)

#=============================================================================#
func _on_line_pressed() -> void:
	_apply_mode("line")

func _on_circle_pressed() -> void:
	_apply_mode("circle")

#=============================================================================#
func _apply_mode(mode: String) -> void:
	if visualizer == null:
		return
	if mode == "circle":
		visualizer.set_mode(visualizer.Mode.CIRCLE)
		circle_radius.visible = true
		line_6.visible = true
	else:
		visualizer.set_mode(visualizer.Mode.LINE)
		circle_radius.visible = false
		line_6.visible = false

#=============================================================================#
