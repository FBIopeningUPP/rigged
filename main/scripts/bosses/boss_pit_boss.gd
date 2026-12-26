extends BossData

func _init() -> void:
	id = "pit_boss"
	title = "Pit boss"
	description = "Face cards give 0 chips and cannot trigger curses"
	target_multiplier = 1
	
func is_card_debuffed(card: CardData) -> bool:
	return card.rank >= CardData.Rank.JACK \
		and card.rank <= CardData.Rank.KING
