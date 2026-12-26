extends CurseData
func _init() -> void:
	id = "even_steven"
	title = "Even Steven"
	description = "Even Number cards give +15 Chips"
	cost = 4
	
func on_card_scored(card: CardData, context: Dictionary) -> void:
	if card.rank <= CardData.Rank.TEN and card.rank % 2 == 0:
		context["card_chips"]=int(context["card_chips"]) + 15
