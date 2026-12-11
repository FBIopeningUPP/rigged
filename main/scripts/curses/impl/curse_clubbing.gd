extends CurseData

func _init() -> void:
	id="clubbing"
	title="Clubbing"
	description="Clubs give +2 Mult"

func on_card_scored(card: CardData, context: Dictionary) -> void:
	if card.suit == CardData.Suit.CLUBS:
		context["mult"]=int(context["mult"]) + 2
	
