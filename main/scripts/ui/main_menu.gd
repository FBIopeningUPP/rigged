extends Control

@onready var play_button: Button = $VBoxContainer/PlayButton
@onready var quit_button: Button = $VBoxContainer/QuitButton
@onready var compendium_button: Button = $VBoxContainer/CompendiumButton
@onready var compendium_panel: CompendiumPanel = $CompendiumPanel

func _ready() -> void:
	theme = CasinoTheme.build()
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	compendium_button.pressed.connect(func() -> void: compendium_panel.open())

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game/casino_table.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
