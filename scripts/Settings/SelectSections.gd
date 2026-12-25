extends Panel

#=============================================================================#
@onready var button_vizualize: Button = $HBoxContainer/ScrollContainer/Buttons/Vizualize
@onready var button_language: Button = $HBoxContainer/ScrollContainer/Buttons/Language
@onready var button_sample: Button = $HBoxContainer/ScrollContainer/Buttons/Sample

@onready var section_vizualize_settings: ScrollContainer = $"../SectionVizualizeSettings"
@onready var section_language: ScrollContainer = $"../SectionLanguage"
@onready var section_sample: ScrollContainer = $"../SectionSample"

#=============================================================================#
func _ready() -> void:
	section_vizualize_settings.visible = true
	section_language.visible = false
	section_sample.visible = false
	signal_conect()

func signal_conect():
	button_vizualize.pressed.connect(_on_vizualize_pressed)
	button_language.pressed.connect(_on_language_pressed)
	button_sample.pressed.connect(_on_sample_pressed)

#=============================================================================#
func _on_vizualize_pressed() -> void:
	_show_section(section_vizualize_settings)

func _on_language_pressed() -> void:
	_show_section(section_language)

func _on_sample_pressed() -> void:
	_show_section(section_sample)

func _show_section(target: Control) -> void:
	section_vizualize_settings.visible = false
	section_language.visible = false
	section_sample.visible = false
	target.visible = true

#=============================================================================#
