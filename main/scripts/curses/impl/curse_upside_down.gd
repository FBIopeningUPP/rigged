extends CurseData

func _init() -> void:
	id = "upside_down"
	title = "Upside Down"
	description = "Your lowest scoring card contirbutes 11 chips"
	cost = 5

func on_card_scored(card: CardData, context: Dictionary) -> void:
	if card == context["lowest_card"]:
		context["card_chips"] = 11
