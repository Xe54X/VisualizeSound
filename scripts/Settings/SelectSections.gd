extends VBoxContainer

#=============================================================================#
@onready var button_visualize: Button = $HBoxContainer/ScrollContainer/Buttons/Visualize
@onready var button_language: Button = $HBoxContainer/ScrollContainer/Buttons/Language
@onready var button_sample: Button = $HBoxContainer/ScrollContainer/Buttons/Sample
@onready var button_updates: Button = $HBoxContainer/ScrollContainer/Buttons/Updates

@onready var section_visualize_settings: ScrollContainer = $"../SectionVisualizeSettings"
@onready var section_language: ScrollContainer = $"../SectionLanguage"
@onready var section_sample: ScrollContainer = $"../SectionSample"
@onready var section_updates: ScrollContainer = $"../SectionUpdates"

#=============================================================================#
func _ready() -> void:
	section_visualize_settings.visible = true
	section_language.visible = false
	section_sample.visible = false
	signal_conect()

func signal_conect():
	button_visualize.pressed.connect(_on_vizualize_pressed)
	button_language.pressed.connect(_on_language_pressed)
	button_sample.pressed.connect(_on_sample_pressed)
	button_updates.pressed.connect(_on_updates_pressed)

#=============================================================================#
func _on_vizualize_pressed() -> void:
	_show_section(section_visualize_settings)

func _on_language_pressed() -> void:
	_show_section(section_language)

func _on_sample_pressed() -> void:
	_show_section(section_sample)

func _on_updates_pressed() -> void:
	_show_section(section_updates)

func _show_section(target: Control) -> void:
	section_visualize_settings.visible = false
	section_language.visible = false
	section_sample.visible = false
	section_updates.visible = false
	target.visible = true

#=============================================================================#
