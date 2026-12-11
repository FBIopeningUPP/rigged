extends CurseData

func _init() -> void:
	id = "spadework"
	title = "Spadework"
	description="Spades give +25 Chips"

func on_card_scored(card: CardData, context: Dictionary) -> void:
	if card.suit == CardData.Suit.SPADES:
		context["card_chips"] = int(context["card_chips"]) + 25
		
