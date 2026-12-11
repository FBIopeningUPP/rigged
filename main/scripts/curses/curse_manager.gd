class_name CurseManager
extends Node

var active_curses: Array[CurseData] = []

func add_curse(curse: CurseData) -> void:
	if curse == null:
		return
	if not active_curses.has(curse):
		active_curses.append(curse)

func remove_curse(curse: CurseData) -> void:
	active_curses.erase(curse)

func clear_curses() -> void:
	active_curses.clear()

func on_round_start(round_manager: RoundManager) -> void:
	for curse in active_curses:
		curse._on_round_start(round_manager)

func on_hand_evaluated(result: Dictionary, context: Dictionary) -> void:
	for curse in active_curses:
		curse.on_hand_evaluated(result, context)

func on_card_scored(card: CardData, context: Dictionary) -> void:
	for curse in active_curses:
		curse.on_card_scored(card, context)

func on_final_score(context: Dictionary) -> void:
	for curse in active_curses:
		curse.on_final_score(context)
