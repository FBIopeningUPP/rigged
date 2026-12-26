extends CurseData

func _init() -> void:
	id = "hoarder"
	title = "Hoarder"
	description = "Gain +2 Mult for each reamining discard"
	cost = 4

func on_final_score(context: Dictionary) -> void:
	var reamining_discards: int = int(context["discards_left"])
	context["mult"] = (
		int(context["mult"]) + reamining_discards * 2
	)
