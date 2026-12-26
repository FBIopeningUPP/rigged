class_name BossData
extends Resource

@export var id: String = ""
@export var title: String = ""
@export_multiline var description: String = ""

@export var target_multiplier: float = 1
@export var minimum_cards: int = 1

func on_round_start(round_manager: RoundManager) -> void:
	pass

func is_card_debuffed(card: CardData) -> bool:
	return false
