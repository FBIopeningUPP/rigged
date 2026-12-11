extends CurseData

func _init() -> void:
	id="royal_tax"
	title="Royal Tax"
	description="Face cards give +20 Chips"

func on_card_scored(card: CardData, context: Dictionary) -> void:
	if card.rank >= CardData.Rank.JACK and card.rank <= CardData.Rank.KING:
		context["card_chips"] = int(context["card_chips"]) + 20
