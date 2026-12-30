class_name ResultPanel
extends PanelContainer

signal play_again_requested()
signal menu_requested()

@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var stats_label: Label = $VBoxContainer/StatsLabel
@onready var play_again_button: Button = $VBoxContainer/PlayAgainButton
@onready var menu_button: Button = $VBoxContainer/MenuButton

func _ready() -> void:
	visible = false
	play_again_button.pressed.connect(func() -> void:
		visible = false
		play_again_requested.emit()
	)
	menu_button.pressed.connect(func() -> void:
		menu_requested.emit()
		get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
	)

func show_results(won: bool, round_reached: int, best_hand: int, curse_count: int, cash:int) -> void:
	visible = true
	title_label.text = "HOUSE BROKEN — YOU WIN!" if won else "BUSTED — HOUSE WINS"
	stats_label.text = (
		"Round Reached! %d\n" % round_reached
		+ "Best hand Score: %d\n" % best_hand
		+ "Curses Collected: %d\n" % curse_count
		+ "Final cash: $%d" % cash
	)
