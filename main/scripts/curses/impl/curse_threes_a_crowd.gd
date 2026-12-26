extends CurseData

func _init() -> void:
	id = "threes_a_crowd"
	title = "Three's a Crowd"
	description = "Three of a Kind gets +5 Mult"
	cost = 4

func on_hand_evaluated(result: Dictionary, context: Dictionary) -> void:
	if int(context["hand_type"]) == HandType.Type.THREE_OF_A_KIND:
		context["mult"]=int(context["mult"]) + 5
