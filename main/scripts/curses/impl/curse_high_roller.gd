extends CurseData

func _init() -> void:
	id = "high_roller"
	title = "High Roller"
	description = "High Card gets +40 Chips and +2 Mult"
	cost = 4

func on_hand_evaluated(result: Dictionary, context: Dictionary) -> void:
	if int(context["hand_type"]) == HandType.Type.HIGH_CARD:
		context["chips"] = int(context["chips"]) + 40
		context["mult"] = int(context["mult"]) + 2
