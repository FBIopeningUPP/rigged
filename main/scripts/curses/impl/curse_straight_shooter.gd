extends CurseData

func _init() -> void:
	id = "straight_shooter"
	title = "Straight Shooter"
	description = "Straights double your Mult"
	cost = 4

func on_hand_evaluated(result: Dictionary, context: Dictionary) -> void:
	if int(context["hand_type"]) == HandType.Type.STRAIGHT:
		context["mult"] = int(context["mult"]) * 2
