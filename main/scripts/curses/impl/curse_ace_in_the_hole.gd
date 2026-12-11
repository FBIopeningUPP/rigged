extends CurseData
func _init() -> void:
	id="ace_in_the_hole"
	title="Ace in the hole"
	description="Aces double your mult"

func on_card_scored(card: CardData, context: Dictionary) -> void:
	if card.rank == CardData.Rank.ACE:
		context["mult"] = int(context["mult"]) * 2
