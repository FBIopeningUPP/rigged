extends CurseData
func _init() -> void:
	id="oddball"
	title="OddBall"
	description="Odd Number cards and Aces give +2 Mult"

func on_card_scored(card: CardData, context: Dictionary) -> void:
	if card.rank == CardData.Rank.ACE or card.rank % 2 == 1:
		context["mult"] = int(context["mult"]) + 2
