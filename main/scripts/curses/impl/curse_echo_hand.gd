extends CurseData

func _init() -> void:
	id = "echo_hand"
	title = "Echo Hand"
	description = "Repeating the same poker hand increases its multiplier"
	cost = 6

func on_hand_evaluated(result: Dictionary, context: Dictionary) -> void:
	var streak: int = int(context["consecutive_count"])
	if streak > 0:
		context["mult"] = int(context["mult"]) + streak
