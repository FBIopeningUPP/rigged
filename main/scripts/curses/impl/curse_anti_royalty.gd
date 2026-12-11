extends CurseData

func _init() -> void:
	id = "anti_royalty"
	title = "Anti-Royalty"
	description = "Jacks, Queens and Kings contribute zero chips"
	cost = 4

func on_card_scored(card: CardData, context: Dictionary) -> void:
	if card.rank >= CardData.Rank.JACK and card.rank <= CardData.Rank.KING:
		context["card_chips"] = 0
