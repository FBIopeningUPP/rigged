extends CurseData

func _init() -> void:
	id="blood_money"
	title="Blood Money"
	description="Heats give +3 Mult."

func on_card_scored(card: CardData, context: Dictionary) -> void:
	if card.suit == CardData.Suit.HEARTS:
		context["mult"]=int(context["mult"]) + 3
