class_name DeckManager
extends RefCounted

var draw_pile: Array[CardData] = []
var hand: Array[CardData] = []
var discard_pile: Array[CardData] = []

func build_standard_deck() -> void:
	draw_pile.clear()
	hand.clear()
	discard_pile.clear()
	
	for suit in range(4):
		for rank in range(2, 15):
			var card := CardData.new()
			card.suit = suit as CardData.Suit
			card.rank = rank as CardData.Rank
			
			draw_pile.append(card)
		
	draw_pile.shuffle()

func draw_cards(count: int) -> Array[CardData]:
	var drawn_cards: Array[CardData] = []
	
	if count <= 0:
		return drawn_cards
		
	while drawn_cards.size() < count:
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				break
			_reshuffle_discard_pile()
		var card := draw_pile.pop_back() as CardData
		hand.append(card)
		drawn_cards.append(card)
	return drawn_cards
	
func discard_cards(cards: Array[CardData]) -> void:
	for card in cards:
		if card == null:
			continue
		if hand.has(card):
			hand.erase(card)
			if not discard_pile.has(card):
				discard_pile.append(card)

func _reshuffle_discard_pile() -> void:
	draw_pile.append_array(discard_pile)
	discard_pile.clear()
	draw_pile.shuffle()
