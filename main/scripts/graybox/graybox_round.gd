extends Control

@onready var score_label: Label = $Main/ScoreLabel
@onready var target_label: Label = $Main/TargetLabel
@onready var hands_label: Label = $Main/HandsLabel
@onready var discards_label: Label = $Main/DiscardsLabel
@onready var preview_label: Label = $Main/PreviewLabel
@onready var hand_cards: HBoxContainer = $Main/HandCards

@onready var play_button: Button = $Main/Actions/PlayButton
@onready var discard_button: Button = $Main/Actions/DiscardButton
@onready var restart_button: Button = $Main/Actions/RestartButton

var round_manager: RoundManager

func _ready() -> void:
	round_manager = RoundManager.new()
	add_child(round_manager)
	
	play_button.pressed.connect(_on_play_pressed)
	discard_button.pressed.connect(_on_discard_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	
	round_manager.start_round()
	_refresh_ui()

func _refresh_ui() -> void:
	score_label.text = "Score: %d" % round_manager.score
	target_label.text = "Target: %d" % round_manager.target_score
	hands_label.text = "Hands: %d" % round_manager.hands_left
	discards_label.text = "Discards: %d" % round_manager.discards_left
	
	_update_preview()
	_update_card_buttons()
	
	var playing := round_manager.round_state == "playing"
	play_button.disabled = (
		not playing
		or round_manager.selected_cards.is_empty()
	)
	discard_button.disabled = (
		not playing
		or round_manager.selected_cards.is_empty()
		or round_manager.discards_left <= 0
	)
	if round_manager.round_state == "won":
		preview_label.text = "ROUND WON! you reached the target"
	elif round_manager.round_state == "lost":
		preview_label.text = "Round lost! retart or try again"

func _update_preview() -> void:
	if round_manager.round_state != "playing":
		return
	var result := round_manager.get_hand_preview()
	if not result["valid"]:
		preview_label.text = "Select cards to see your hand"
		return
	var hand_name := _get_hand_name(result["type"])
	preview_label.text = "%s | Chips: %d | Mult: x%d | Scoring cards: %d" % [
		hand_name,
		result["base_chips"],
		result["base_mult"],
		result["scoring_cards"].size()
	]

func _update_card_buttons() -> void:
	for child in hand_cards.get_children():
		child.queue_free()
	for card in round_manager.deck.hand:
		var card_button := Button.new()
		card_button.text = _get_card_name(card)
		card_button.toggle_mode = true
		card_button.custom_minimum_size = Vector2(75, 110)
		card_button.button_pressed = round_manager.selected_cards.has(card)
		
		card_button.toggled.connect(
			_on_card_toggled.bind(card, card_button)
		)
		
		hand_cards.add_child(card_button)

func _on_card_toggled(
	toggled_on: bool,
	card: CardData,
	button: Button
) -> void:
	var accepted := round_manager.toggle_card_selection(card)
	if not accepted:
		button.set_pressed_no_signal(false)
	_refresh_ui()

func _on_play_pressed() -> void:
	var result := round_manager.play_hand()
	if result.is_empty():
		return
	print(
		"Played %s for %s points. Total: %d" % [
			_get_hand_name(result["type"]),
			result["hand_score"],
			result["total_score"]
		]
	)
	_refresh_ui()

func _on_discard_pressed() -> void:
	if round_manager.discard_selected():
		_refresh_ui()

func _on_restart_pressed() -> void:
	round_manager.restart_round()
	_refresh_ui()

func _get_card_name(card: CardData) -> String:
	var rank_name := ""
	match card.rank:
		11:
			rank_name = "J"
		12:
			rank_name = "Q"
		13:
			rank_name = "K"
		14:
			rank_name = "A"
		_:
			rank_name = str(card.rank)
	var suit_name := ""
	match card.suit:
		CardData.Suit.SPADES:
			suit_name = "♠"
		CardData.Suit.HEARTS:
			suit_name = "♥"
		CardData.Suit.DIAMONDS:
			suit_name = "♦"
		CardData.Suit.CLUBS:
			suit_name = "♣"
	return rank_name + suit_name

func _get_hand_name(type: int) -> String:
	match type:
		HandType.Type.HIGH_CARD:
			return "high card"
		HandType.Type.PAIR:
			return "pair"
		HandType.Type.TWO_PAIR:
			return "two pair"
		HandType.Type.THREE_OF_A_KIND:
			return "three of a kind"
		HandType.Type.STRAIGHT:
			return "straight"
		HandType.Type.FLUSH:
			return "flush"
		HandType.Type.FULL_HOUSE:
			return "full house"
		HandType.Type.FOUR_OF_A_KIND:
			return "four of a kind"
		HandType.Type.STRAIGHT_FLUSH:
			return "stragith flush"
	return "invalid"
