extends Control

@onready var play_button: Button = $CenterContainer/VBoxContainer/PlayButton
@onready var quit_button: Button = $CenterContainer/VBoxContainer/QuitButton
@onready var compendium_button: Button = $CenterContainer/VBoxContainer/CompendiumButton
@onready var compendium_panel: CompendiumPanel = $CompendiumPanel
@onready var stake_option: OptionButton = $CenterContainer/VBoxContainer/StakeOption
@onready var deck_option: OptionButton = $CenterContainer/VBoxContainer/DeckOption
@onready var endless_check: CheckButton = $CenterContainer/VBoxContainer/EndlessCheck

func _ready() -> void:
	theme = CasinoTheme.build()
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	compendium_button.pressed.connect(func() -> void: compendium_panel.open())
	
	stake_option.clear()
	for stake in GameConfig.Stake.values():
		stake_option.add_item(GameConfig.get_stake_name(stake), stake)
	stake_option.selected = GameConfig.selected_stake
	stake_option.item_selected.connect(func(idx: int) -> void: GameConfig.selected_stake = idx as GameConfig.Stake)
	
	deck_option.clear()
	for preset in DeckPreset.get_all():
		deck_option.add_item(preset.title, preset.preset)
	deck_option.selected = GameConfig.selected_deck if "selected_deck" in GameConfig else 0
	deck_option.item_selected.connect(func(idx: int) -> void: if "selected_deck" in GameConfig: GameConfig.selected_deck = idx as DeckPreset.Preset)
	
	endless_check.button_pressed = GameConfig.endless_mode
	endless_check.toggled.connect(func(on: bool) -> void: GameConfig.endless_mode = on)
	play_button.grab_focus()

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game/casino_table.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
