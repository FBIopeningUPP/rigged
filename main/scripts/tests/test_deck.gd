extends Node

func _ready() -> void:
	seed(12345)
	var deck := DeckManager.new()
	
	_test_build_deck(deck)
	_test_draw_cards(deck)
	_test_discard_deck(deck)
	_test_reshuffle(deck)
	print("all deck test pased")

func _test_build_deck(deck: DeckManager) -> void:
	deck.build_standard_deck()
	assert(deck.draw_pile.size() == 52, "deck sohuld container 52 car")
	var unique_ids: Dictionary = {}
	for card in deck.draw_pile:
		var card_id := card.get_instance_id()
		assert(not unique_ids.has(card_id), "duplicate card instance found")
		unique_ids[card_id] = true
	assert(unique_ids.size() == 52, "all card should be unqieue")
	print("pass staadnard deck createion")

func _test_draw_cards(deck: DeckManager) -> void:
	var drawn := deck.draw_cards(8)
	assert(drawn.size() == 8, "should draw 8 cards")
	assert(deck.draw_pile.size() == 44, "44 card should reamin")
	assert(deck.hand.size() == 8, "hand size 8")
	print("pass: drawing cards")
	
func _test_discard_deck(deck: DeckManager) -> void:
	var cards_to_discard: Array[CardData] = []
	for i in range(5):
		cards_to_discard.append(deck.hand[i])
	cards_to_discard.append(deck.hand[0])
	deck.discard_cards(cards_to_discard)
	assert(deck.hand.size() == 3, "hand should contain 3carsd")
	assert(deck.discard_pile.size() == 5, "discard pile should contain 5 unqieu cards")
	print("pass disacrdong cards")

func _test_reshuffle(deck: DeckManager) -> void:
	var drawn := deck.draw_cards(50)
	assert(drawn.size() == 49, "should draw all reamnning available cards")
	assert(deck.draw_pile.is_empty(), "draw pile should be empty")
	assert(deck.discard_pile.is_empty(), "dicard pile should be empty")
	assert(deck.hand.size() == 52, "alll cards should now be in hand")
	
	var extra_draw := deck.draw_cards(1)
	assert(extra_draw.is_empty(), "cannot draw from empty deck")
	print("pass automatic reshuffle and empty deck handle")
