class_name CardData
extends Resource

enum Suit {
	SPADES,
	HEARTS,
	DIAMONDS,
	CLUBS
}

enum Rank {
	TWO = 2,
	THREE,
	FOUR,
	FIVE,
	SIX,
	SEVEN,
	EIGHT,
	NINE,
	TEN,
	JACK,
	QUEEN,
	KING,
	ACE
}

enum Edition {
	NORMAL,
	NEON_FOIL,
	GLASS,
	BURNED
}

@export var edition: Edition = Edition.NORMAL

var suit: Suit = Suit.SPADES
var rank: Rank = Rank.TWO

func get_base_chips() -> int:
	if rank == Rank.ACE:
		return 11
	if rank >= Rank.JACK:
		return 10
	return rank

func get_edition_name() -> String:
	match edition:
		Edition.NEON_FOIL:
			return "NEON"
		Edition.GLASS:
			return "GLASS"
		Edition.BURNED:
			return "BURNED"
	return ""

func get_edition_ting() -> Color:
	match edition:
		Edition.NEON_FOIL:
			return Color(0.4, 0.95, 1)
		Edition.GLASS:
			return Color(0.75, 0.9, 1, 0.75)
		Edition.BURNED:
			return Color(1, 0.45, 0.2)
	return Color.WHITE
