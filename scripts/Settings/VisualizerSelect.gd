extends HBoxContainer

#=============================================================================#
@onready var button_line: Button = $Line
@onready var button_circle: Button = $Circle
@onready var visualizer: ColorRect = $"../../../../../VBoxContainer/Visualizer/Visualizer"

#=============================================================================#
func _ready() -> void:
	signal_conect()

func signal_conect():
	button_line.pressed.connect(_on_line_pressed)
	button_circle.pressed.connect(_on_circle_pressed)

#=============================================================================#
func _on_line_pressed() -> void:
	visualizer.set_mode(visualizer.Mode.LINE)

func _on_circle_pressed() -> void:
	visualizer.set_mode(visualizer.Mode.CIRCLE)

#=============================================================================#
