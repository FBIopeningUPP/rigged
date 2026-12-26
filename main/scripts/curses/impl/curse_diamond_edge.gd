extends CurseData

func _init() -> void:
	id = "diamond_edge"
	title = "Diamond Edge"
	description = "Diamonds give +15 chips +1 mult"
	cost = 4

func on_card_scored(card: CardData, context: Dictionary) -> void:
	if card.suit == CardData.Suit.DIAMONDS:
		context["card_chips"]=int(context["card_chips"]) + 15
		context["mult"]=int(context["mult"]) + 1
