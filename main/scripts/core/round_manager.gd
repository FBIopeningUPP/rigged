class_name RoundManager
extends Node

const STARTING_HAND_SIZE := 8
const MAX_SELECTED_CARDS := 5
const STARTING_HANDS := 4
const STARTING_DISCARDS := 3
const STARTING_TARGET := 300

var deck: DeckManager
var curse_manager: CurseManager
var score: int = 0
var target_score: int = STARTING_TARGET
var hands_left: int = STARTING_HANDS
var discards_left: int = STARTING_DISCARDS
var selected_cards: Array[CardData] = []
var round_state: String = "playing"
var last_hand_type: int = HandType.Type.INVALID
var consecutive_count: int = 0

func _ready() -> void:
	curse_manager = CurseManager.new()
	add_child(curse_manager)

func add_curse(curse:CurseData) -> void:
	curse_manager.add_curse(curse)

func remove_curse(curse: CurseData) -> void:
	curse_manager.remove_curse(curse)

func start_round(target: int = STARTING_TARGET, curses: Array[CurseData] = []) -> void:
	score = 0
	target_score = STARTING_TARGET
	hands_left = STARTING_HANDS
	discards_left = STARTING_DISCARDS
	selected_cards.clear()
	round_state = "playing"
	
	last_hand_type = HandType.Type.INVALID
	consecutive_count = 0
	
	if deck == null:
		deck = DeckManager.new()
	
	curse_manager.clear_curses()
	for curse in curses:
		curse_manager.add_curse(curse)
	deck.build_standard_deck()
	deck.draw_cards(STARTING_HAND_SIZE)
	curse_manager.on_round_start(self)
	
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
		return _invalid_hand_result()
	return _calculate_hand_result(selected_cards)

func _calculate_hand_result(cards: Array[CardData]) -> Dictionary:
	var result := HandEvaluator.evaluate(cards)
	if not result["valid"]:
		return result
	var hand_type: int = result["type"]
	var next_streak := 0
	if hand_type == last_hand_type:
		next_streak = consecutive_count + 1
	var scoring_cards: Array = result["scoring_cards"]
	var lowest_card: CardData = null
	for card in scoring_cards:
		if lowest_card == null or card.rank < lowest_card.rank:
			lowest_card = card
	var context := {
		"chips": int(result["base_chips"]),
		"mult": int(result["base_mult"]),
		"hand_type": hand_type,
		"last_hand_type": last_hand_type,
		"consecutive_count": next_streak,
		"lowest_card": lowest_card,
		"card_chips": 0,
		"hands_left": hands_left,
		"discards_left": discards_left,
	}
	curse_manager.on_hand_evaluated(result, context)
	for card in scoring_cards:
		context["card_chips"] = card.get_base_chips()
		curse_manager.on_card_scored(card, context)
		context["chips"] = (
			int(context["chips"])
			+ int(context["card_chips"])
		)
	curse_manager.on_final_score(context)
	result["base_chips"] = int(context["chips"])
	result["base_mult"] = int(context["mult"])
	result["hand_score"] = (
		int(context["chips"]) * int(context["mult"])
	)
	result["context"] = context
	return result

func play_hand() -> Dictionary:
	if round_state != "playing":
		return {}
	if selected_cards.is_empty() or hands_left <= 0:
		return {}
	var result := _calculate_hand_result(selected_cards)
	if not result["valid"]:
		return {}
	var played_type: int = result["type"]
	if played_type == last_hand_type:
		consecutive_count += 1
	else:
		consecutive_count = 0
	last_hand_type = played_type
	var hand_score: int = result["hand_score"]
	score += hand_score
	hands_left -= 1
	var played_cards := selected_cards.duplicate()
	selected_cards.clear()
	deck.discard_cards(played_cards)
	
	_draw_to_hand_size()
	_check_round_end()
	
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

func _invalid_hand_result() -> Dictionary:
	return {
		"valid": false,
		"type": HandType.Type.INVALID,
		"base_chips": 0,
		"base_mult": 0,
		"scoring_cards": [],
	}
