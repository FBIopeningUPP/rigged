extends CurseData

func _init() -> void:
	id = "double_or_nothing"
	title = "Double or Nothing"
	description = "Lose 1 discard. Double your final chips"
	cost = 5

func on_round_start(round_manager: RoundManager) -> void:
	round_manager.discards_left = maxi (
		0,
		round_manager.discards_left - 1
	)

func on_final_score(context: Dictionary) -> void:
	context["chips"] = int(context["chips"]) * 2
