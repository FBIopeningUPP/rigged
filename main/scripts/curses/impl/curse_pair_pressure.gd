extends CurseData
func _init() -> void:
	id="pair_pressure"
	title="Pair Pressure"
	description="Pairs and Two Pairs get +4 Mult"

func on_hand_evaluated(result: Dictionary, context: Dictionary) -> void:
	var hand_type: int = int(context["hand_type"])
	if hand_type == HandType.Type.PAIR or hand_type == HandType.Type.TWO_PAIR:
		context["mult"] = int(context["mult"]) + 4
