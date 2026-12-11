class_name RoundManager
extends Node

const STARTING_HAND_SIZE := 8
const MAX_SELECTED_CARDS := 5
const STARTING_HANDS := 4
const STARTING_DISCARDS := 3
const STARTING_TARGET := 300

var deck: DeckManager
var score: int = 0
var target_score: int = STARTING_TARGET
var hands_left: int = STARTING_HANDS
var discards_left: int = STARTING_DISCARDS
var selected_cards: Array[CardData] = []
var round_state: String = "playing"

func start_round() -> void:
	score = 0
	target_score = STARTING_TARGET
	hands_left = STARTING_HANDS
	discards_left = STARTING_DISCARDS
	selected_cards.clear()
	round_state = "playing"
	
	if deck == null:
		deck = DeckManager.new()
	
	deck.build_standard_deck()
	deck.draw_cards(STARTING_HAND_SIZE)

func toggle_card_selection(card: CardData) -> bool:
	if round_state != "playing":
		return false
	if not deck.hand.has(card):
		return false
	if selected_cards.has(card):
		selected_cards.erase(card)
		return true
	if selected_cards.size() >= MAX_SELECTED_CARDS:
		return false
	selected_cards.append(card)
	return true

func get_hand_preview() -> Dictionary:
	if selected_cards.is_empty():
		return {
			"valid": false,
			"type": HandType.Type.INVALID,
			"base_chips": 0,
			"base_mult": 0,
			"scoring_cards": []
		}
	return HandEvaluator.evaluate(selected_cards)

func play_hand() -> Dictionary:
	if round_state != "playing":
		return {}
	if selected_cards.is_empty() or hands_left <= 0:
		return {}
	var result := HandEvaluator.evaluate(selected_cards)
	if not result["valid"]:
		return {}
	var hand_score: int = result["base_chips"]
	for card in result["scoring_cards"]:
		hand_score += card.get_base_chips()
	
	hand_score *= result["base_mult"]
	score += hand_score
	hands_left -= 1
	
	var played_cards := selected_cards.duplicate()
	selected_cards.clear()
	
	deck.discard_cards(played_cards)
	_draw_to_hand_size()
	_check_round_end()
	
	result["hand_score"] = hand_score
	result["total_score"] = score
	
	return result

func discard_selected() -> bool:
	if round_state != "playing":
		return false
	if selected_cards.is_empty() or discards_left <= 0:
		return false
	var cards_to_discard := selected_cards.duplicate()
	selected_cards.clear()
	deck.discard_cards(cards_to_discard)
	discards_left -= 1
	_draw_to_hand_size()
	return true

func restart_round() -> void:
	start_round()

func _draw_to_hand_size() -> void:
	var cards_needed := STARTING_HAND_SIZE - deck.hand.size()
	if cards_needed > 0:
		deck.draw_cards(cards_needed)

func _check_round_end() -> void:
	if score >= target_score:
		round_state = "won"
	elif hands_left <= 0:
		round_state = "lost"
