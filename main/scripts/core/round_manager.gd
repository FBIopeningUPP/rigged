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
var rigged: RiggedManager
var bonus_chips: int = 0
var bonus_mult: int = 0
var selected_deck_preset: DeckPreset.Preset = DeckPreset.Preset.STANDARD
var owned_vouchers: Array[VoucherData] = []

func _ready() -> void:
	curse_manager = CurseManager.new()
	add_child(curse_manager)

func add_curse(curse:CurseData) -> void:
	curse_manager.add_curse(curse)

func remove_curse(curse: CurseData) -> void:
	curse_manager.remove_curse(curse)

func start_round(target: int = STARTING_TARGET, curses: Array[CurseData] = []) -> void:
	score = 0
	target_score = target
	hands_left = maxi(0, STARTING_HANDS - GameConfig.get_hand_penalty()) + VoucherData.count_kind(owned_vouchers, VoucherData.Kind.EXTRA_HAND)
	discards_left = maxi(0, STARTING_DISCARDS - GameConfig.get_discard_penalty()) + VoucherData.count_kind(owned_vouchers, VoucherData.Kind.EXTRA_DISCARD)
	selected_cards.clear()
	round_state = "playing"
	
	last_hand_type = HandType.Type.INVALID
	consecutive_count = 0
	bonus_chips = 0
	bonus_mult = 0
	
	if deck == null:
		deck = DeckManager.new()
	
	curse_manager.clear_curses()
	for curse in curses:
		curse_manager.add_curse(curse)
	DeckPreset.apply_to_deck(selected_deck_preset, deck)
	deck.draw_cards(STARTING_HAND_SIZE)
	curse_manager.on_round_start(self)
	
	if rigged == null:
		rigged = RiggedManager.new()
		add_child(rigged)
		rigged.caught_cheating.connect(_on_caught_cheating)
	rigged.reset_round()
	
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
		"chips": int(result["base_chips"]) + bonus_chips,
		"mult": int(result["base_mult"]) + bonus_mult,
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
	
	for card in result["scoring_cards"]:
		if card.edition == CardData.Edition.GLASS and randf() < 0.5:
			deck.discard_pile.erase(card)
	
	_draw_to_hand_size()
	_check_round_end()
	
	for card in result["scoring_cards"]:
		var card_chips: int = card.get_base_chips()
		match card.edition:
			CardData.Edition.NEON_FOIL:
				card_chips += 25
			CardData.Edition.GLASS:
				result["context"]["mult"] = int(result["context"]["mult"]) * 2
			CardData.Edition.BURNED:
				result["context"]["mult"] = int(result["context"]["mult"]) + 4
		card += card_chips
	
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

func stash_selected_to_sleeve() -> bool:
	if round_state != "playing" or selected_cards.size() != 1:
		return false
	var card := selected_cards[0]
	if rigged.stash_card(card, deck.hand):
		selected_cards.clear()
		_draw_to_hand_size()
		return true
	return false

func swap_selected_with_sleeve(sleeve_index: int) -> bool:
	if round_state != "playing" or selected_cards.size() != 1:
		return false
	var card := selected_cards[0]
	if rigged.swap_with_sleeve(sleeve_index, card, deck.hand):
		selected_cards.clear()
		return true
	return false

func _on_caught_cheating(_penalty_text: String) -> void:
	hands_left = maxi(0, hands_left - 1)
	_check_round_end()
