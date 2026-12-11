class_name CurseData
extends Resource

@export var id: String = ""
@export var title: String = ""
@export_multiline var description: String = ""
@export var cost: int = 0

func _on_round_start(round_manager: RoundManager) -> void:
	pass

func on_card_scored(card: CardData, context: Dictionary) -> void:
	pass

func on_hand_evaluated(result: Dictionary, context: Dictionary) -> void:
	pass

func on_final_score(context: Dictionary) -> void:
	pass
