extends VBoxContainer

#=============================================================================#
@onready var button_line: Button = $Buttons/Line
@onready var button_circle: Button = $Buttons/Circle
@onready var button_square: Button = $Buttons/Square
@onready var button_triangle: Button = $Buttons/Triangle
@onready var visualizer: ColorRect = $"../../../../../../VBoxContainer/Visualizer/Visualizer"
@onready var shape_radius: VBoxContainer = $"../ShapeRadius"
@onready var line: HSeparator = $"../Line4"

#=============================================================================#
func _ready() -> void:
	signal_conect()
	_apply_mode("line")

func signal_conect():
	button_line.pressed.connect(_on_line_pressed)
	button_circle.pressed.connect(_on_circle_pressed)
	button_square.pressed.connect(_on_square_pressed)
	button_triangle.pressed.connect(_on_triangle_pressed)

#=============================================================================#
func _on_line_pressed() -> void:
	_apply_mode("line")

func _on_circle_pressed() -> void:
	_apply_mode("circle")

func _on_square_pressed() -> void:
	_apply_mode("square")

func _on_triangle_pressed() -> void:
	_apply_mode("triangle")

#=============================================================================#
func _apply_mode(mode: String) -> void:
	if visualizer == null:
		return
	match mode:
		"circle":
			visualizer.set_mode(visualizer.Mode.CIRCLE)
		"square":
			visualizer.set_mode(visualizer.Mode.SQUARE)
		"triangle":
			visualizer.set_mode(visualizer.Mode.TRIANGLE)
		_:
			visualizer.set_mode(visualizer.Mode.LINE)
	var show_shape_settings: bool = mode != "line"
	shape_radius.visible = show_shape_settings
	line.visible = show_shape_settings

#=============================================================================#
