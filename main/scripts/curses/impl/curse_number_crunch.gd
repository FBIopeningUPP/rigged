extends CurseData

func _init() -> void:
	id = "number_crunch"
	title = "Number Crunch"
	description = "Number cards contribute their chips twice"
	cost = 4
	
func on_card_scored(card: CardData, context: Dictionary) -> void:
	if card.rank <= CardData.Rank.TEN:
		context["card_chips"] = (
			int(context["card_chips"])
			+ card.get_base_chips()
		)
