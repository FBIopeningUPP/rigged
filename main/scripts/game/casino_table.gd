extends Node3D

const CARD_SCENE := preload("res://scenes/card/card_3d.tscn")

const HAND_NAMES := {
	HandType.Type.HIGH_CARD: "High Card",
	HandType.Type.PAIR: "Pair",
	HandType.Type.TWO_PAIR: "Two Pair",
	HandType.Type.THREE_OF_A_KIND: "Three of a Kind",
	HandType.Type.STRAIGHT: "Straight",
	HandType.Type.FLUSH: "Flush",
	HandType.Type.FULL_HOUSE: "Full House",
	HandType.Type.FOUR_OF_A_KIND: "Four of a Kind",
	HandType.Type.STRAIGHT_FLUSH: "Straight Flush",
}

@onready var hand_anchor: Marker3D = $HandAnchor
@onready var cards_container: Node3D = $Cards

@onready var score_label: Label = $HUD/Main/UI/ScoreLabel
@onready var target_label: Label = $HUD/Main/UI/TargetLabel
@onready var hands_label: Label = $HUD/Main/UI/HandsLabel
@onready var discards_label: Label = $HUD/Main/UI/DiscardsLabel
@onready var preview_label: Label = $HUD/Main/UI/PreviewLabel

@onready var play_button: Button = $HUD/Main/UI/Actions/PlayButton
@onready var discard_button: Button = $HUD/Main/UI/Actions/DiscardButton
@onready var restart_button: Button = $HUD/Main/UI/Actions/RestartButton

var round_manager: RoundManager


func _ready() -> void:
	round_manager = RoundManager.new()
	add_child(round_manager)

	play_button.pressed.connect(_on_play_pressed)
	discard_button.pressed.connect(_on_discard_pressed)
	restart_button.pressed.connect(_on_restart_pressed)

	round_manager.start_round()
	_refresh_all()


func _refresh_all() -> void:
	_refresh_cards()
	_refresh_hud()


func _refresh_cards() -> void:
	for child in cards_container.get_children():
		cards_container.remove_child(child)
		child.queue_free()

	var hand := round_manager.deck.hand
	var count := hand.size()

	for i in range(count):
		var card: Card3D = CARD_SCENE.instantiate()
		var offset := float(i) - float(count - 1) / 2.0

		card.position = hand_anchor.position + Vector3(offset * 1.0, 0.0, abs(offset) * 0.06)
		card.rotation_degrees.y = -offset * 3.0

		cards_container.add_child(card)
		card.set_card(hand[i])
		card.set_selected(round_manager.selected_cards.has(hand[i]))
		card.clicked.connect(_on_card_clicked)


func _refresh_hud() -> void:
	score_label.text = "Score: %d" % round_manager.score
	target_label.text = "Target: %d" % round_manager.target_score
	hands_label.text = "Hands: %d" % round_manager.hands_left
	discards_label.text = "Discards: %d" % round_manager.discards_left

	var playing := round_manager.round_state == "playing"
	var no_selection := round_manager.selected_cards.is_empty()

	play_button.disabled = not playing or no_selection
	discard_button.disabled = not playing or no_selection or round_manager.discards_left <= 0

	match round_manager.round_state:
		"won":
			preview_label.text = "ROUND WON!"
		"lost":
			preview_label.text = "ROUND LOST! Press Restart."
		_:
			_update_preview()


func _update_preview() -> void:
	var result := round_manager.get_hand_preview()
	if not result["valid"]:
		preview_label.text = "Select cards to play."
		return

	preview_label.text = "%s | Chips: %d | Mult: x%d" % [
		HAND_NAMES.get(result["type"], "Invalid"),
		result["base_chips"],
		result["base_mult"],
	]


func _on_card_clicked(card: Card3D) -> void:
	if round_manager.round_state != "playing":
		return
	round_manager.toggle_card_selection(card.card_data)
	_refresh_all()


func _on_play_pressed() -> void:
	var result := round_manager.play_hand()
	if result.is_empty():
		return
	print("Scored %d points. Total: %d" % [result["hand_score"], result["total_score"]])
	_refresh_all()


func _on_discard_pressed() -> void:
	if round_manager.discard_selected():
		_refresh_all()


func _on_restart_pressed() -> void:
	round_manager.restart_round()
	_refresh_all()
