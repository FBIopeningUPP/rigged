class_name  CardTooltip
extends PanelContainer

@onready var info_label: Label = $InfoLabel

const SUIT_NAMES := {
	CardData.Suit.SPADES: "Spades",
	CardData.Suit.HEARTS: "Hearts",
	CardData.Suit.DIAMONDS: "Diamonds",
	CardData.Suit.CLUBS: "Clubs",
}

const RANK_NAMES := {
	11: "Jack",
	12: "Queen",
	13: "King",
	14: "Ace",
}

func _ready() -> void:
	visible = false
	theme_type_variation = "SmallPanel"
	
func show_card(card: CardData) -> void:
	if card == null:
		hide_tooltip()
		return
	
	var rank_str: String = RANK_NAMES.get(card.rank, str(card.rank))
	var suit_str: String = SUIT_NAMES.get(card.suit, "?")
	var chips: int = card.get_base_chips()
	var line := "%s of %s | %d Chips" % [rank_str, suit_str, chips]
	
	match card.edition:
		CardData.Edition.NEON_FOIL:
			line += " | NEON (+25 Chips)"
		CardData.Edition.GLASS:
			line += " | Glass (x2 Mult, 50% Shatter)"
		CardData.Edition.BURNED:
			line += " | Burned (+4 Mult)"
	
	info_label.text = line
	visible = true

func hide_tooltip() -> void:
	visible = false
