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

var suit: Suit = Suit.SPADES
var rank: Rank = Rank.TWO

func get_base_chips() -> int:
	if rank == Rank.ACE:
		return 11
	if rank >= Rank.JACK:
		return 10
	return rank
