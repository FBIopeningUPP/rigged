extends CurseData

func _init() -> void:
	id = "flush_rush"
	title = "Flush Rush"
	description = "Flushes get 60+ Chips"

func on_hand_evaluated(result: Dictionary, context: Dictionary) -> void:
	if int(context["hand_type"]) == HandType.Type.FLUSH:
		context["chips"]=int(context["chips"]) + 60
