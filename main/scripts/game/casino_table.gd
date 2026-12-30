
extends Node3D

const CURSE_DOUBLE_OR_NOTHING = preload(
	"res://scripts/curses/impl/curse_double_or_nothing.gd"
)

const CURSE_NUMBER_CRUNCH = preload(
	"res://scripts/curses/impl/curse_number_crunch.gd"
)

const CURSE_ANTI_ROYALTY = preload(
	"res://scripts/curses/impl/curse_anti_royalty.gd"
)

const CURSE_ECHO_HAND = preload(
	"res://scripts/curses/impl/curse_echo_hand.gd"
)

const CURSE_UPSIDE_DOWN = preload(
	"res://scripts/curses/impl/curse_upside_down.gd"
)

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

const CARD_SPACING := 1.0
const CARD_FAN_ANGLE := 3.0
const DEAL_DELAY := 0.06

@onready var camera: Camera3D = $Camera3D

@onready var hand_anchor: Marker3D = $HandAnchor
@onready var deck_anchor: Marker3D = $DeckAnchor
@onready var play_zone: Marker3D = $PlayZone

@onready var cards_container: Node3D = $Cards
@onready var chip_stack: ChipStack3D = $ChipStack3D

@onready var round_label: Label = $HUD/Main/UI/RoundLabel
@onready var score_label: Label = $HUD/Main/UI/ScoreLabel
@onready var target_label: Label = $HUD/Main/UI/TargetLabel
@onready var hands_label: Label = $HUD/Main/UI/HandsLabel
@onready var discards_label: Label = $HUD/Main/UI/DiscardsLabel
@onready var preview_label: Label = $HUD/Main/UI/PreviewLabel
@onready var curses_bar: HBoxContainer = $HUD/Main/UI/CursesBar

@onready var play_button: Button = $HUD/Main/ActionBar/PlayButton
@onready var discard_button: Button = $HUD/Main/ActionBar/DiscardButton
@onready var restart_button: Button = $HUD/Main/ActionBar/RestartButton

@onready var boss_banner: BossBanner = $HUD/BossBanner
@onready var end_state_label: Label = $HUD/Main/UI/EndStateLabel

@onready var suspicion_bar: ProgressBar = $HUD/Main/UI/SuspicionBar
@onready var stash_button: Button = $HUD/Main/ActionBar/StashButton
@onready var sleeve_container: HBoxContainer = $HUD/Main/UI/SleeveContainer
@onready var dealer: Dealer3D = $Dealer3D
@onready var loaded_dice: LoadedDice3D = $LoadedDice3D
@onready var juice: TableJuice = $TableJuice
@onready var floor_theme: FloorThemeController = $FloorThemeController
@onready var shot_clock: ShotClock = $ShotClock
@onready var results_panel: ResultPanel = $HUD/ResultsPanel
@onready var pause_menu: PauseMenu = $HUD/PauseMenu
@onready var modifiers_bar: ActiveModifiersBar = $HUD/ModifiersBar
@onready var card_tooltip: CardTooltip = $HUD/CardTooltip

var round_manager: RoundManager

var card_nodes: Dictionary = {}

var is_animating: bool = false

var camera_rest_position: Vector3
var camera_rest_rotation: Vector3

var camera_tween: Tween

var run_manager: RunManager
var best_hand_score: int = 0
@onready var shop_panel = $HUD/ShopPanel

func _ready() -> void:
	var ui_theme := CasinoTheme.build()
	$HUD/Main.theme = ui_theme
	for child in $HUD.get_children():
		if child is Control:
			child.theme = ui_theme

	run_manager = RunManager.new()
	add_child(run_manager)
	run_manager.start_run()
	
	round_manager = RoundManager.new()
	add_child(round_manager)
	round_manager.owned_vouchers = run_manager.owned_vouchers
	round_manager.start_round(run_manager.get_target_score(), run_manager.owned_curses)
	_check_boss_debt()
	loaded_dice.reset_round()
	floor_theme.apply_for_round(run_manager.current_round)
	modifiers_bar.refresh(run_manager.owned_curses, run_manager.owned_vouchers)
	SaveManager.record_round_reached(run_manager.current_round)
	loaded_dice.rolled.connect(_on_dice_rolled)
	shot_clock.expired.connect(_on_shot_clock_expired)
	shot_clock.urgent_warning.connect(func(_seconds: int) -> void: juice.shake(0.05))
	shot_clock.urgent_warning.connect(func(_seconds: int) -> void: AudioManager.play_chip())
	
	stash_button.pressed.connect(_on_stash_pressed)
	round_manager.rigged.suspicion_changed.connect(func(val: int) -> void: suspicion_bar.value = val)
	round_manager.rigged.suspicion_changed.connect(dealer.set_suspicion)
	round_manager.rigged.sleeve_updated.connect(_refresh_sleeve_ui)
	round_manager.rigged.caught_cheating.connect(func(msg: String) -> void: preview_label.text = msg)
	round_manager.rigged.caught_cheating.connect(func(_msg: String) -> void: dealer.react_slam())
	round_manager.rigged.caught_cheating.connect(func(_msg: String) -> void: juice.shake(0.32))
	round_manager.rigged.caught_cheating.connect(func(_msg: String) -> void: juice.burst_at(dealer.global_position, Color(1.0, 0.1, 0.15), 40))
	
	camera_rest_position = camera.position
	camera_rest_rotation = camera.rotation
	
	play_button.pressed.connect(_on_play_pressed)
	discard_button.pressed.connect(_on_discard_pressed)
	restart_button.pressed.connect(_on_restart_pressed)

	shop_panel.setup(run_manager)
	shop_panel.next_round_requested.connect(_on_shop_next_round)
	results_panel.play_again_requested.connect(_on_play_again_requested)
	pause_menu.restart_requested.connect(_on_play_again_requested)
	await _play_boss_intro()
	await _deal_hand()

func _play_boss_intro() -> void:
	var rim := $TableBase.material_override as ShaderMaterial
	if run_manager.active_boss == null:
		dealer.react_boss_lean(false)
		if rim != null:
			rim.set_shader_parameter("pulse_speed", 2.0)
			rim.set_shader_parameter("rim_color", Color(0.25, 0.92, 1.0))
		return
	var boss := run_manager.active_boss
	dealer.react_boss_lean(true)
	if rim != null:
		rim.set_shader_parameter("pulse_speed", 5.5)
		rim.set_shader_parameter("rim_color", Color(1.0, 0.15, 0.2))
	juice.shake(0.2)
	await boss_banner.play_intro(boss.title, boss.description)

func _deal_hand() -> void:
	is_animating = true
	_update_button_states()

	var hand := round_manager.deck.hand
	var count := hand.size()

	var last_tween: Tween

	for i in range(count):
		var data: CardData = hand[i]

		if card_nodes.has(data):
			continue

		var card: Card3D = CARD_SCENE.instantiate()
		cards_container.add_child(card)

		card.set_card(data)

		var deck_position := cards_container.to_local(
			deck_anchor.global_position
		)

		var offset := float(i) - float(count - 1) / 2.0

		var target_position := cards_container.to_local(
			hand_anchor.global_position
		)

		target_position += Vector3(
			offset * CARD_SPACING,
			0.0,
			abs(offset) * 0.06
		)

		var target_rotation := Vector3(
			0.0,
			deg_to_rad(-offset * CARD_FAN_ANGLE),
			0.0
		)

		card.position = deck_position
		card.rotation = target_rotation

		card.set_home_transform(
			target_position,
			target_rotation
		)

		card.set_face_up_immediate(false)

		card.clicked.connect(_on_card_clicked)
		card.hovered.connect(func(c: Card3D) -> void: card_tooltip.show_card(c.card_data))
		card.unhovered.connect(func(_c: Card3D) -> void: card_tooltip.hide_tooltip())

		card_nodes[data] = card

		last_tween = card.animate_to(
			target_position,
			target_rotation,
			0.35
		)

		card.flip(true, 0.3)

		await get_tree().create_timer(DEAL_DELAY).timeout

	if last_tween:
		await last_tween.finished

	is_animating = false

	_update_hud()

	if round_manager.round_state == "playing" and run_manager.active_boss != null:
		shot_clock.start(15.0)


func _sync_hand() -> void:
	var current_hand := round_manager.deck.hand

	for data in card_nodes.keys():
		if not current_hand.has(data):
			var old_card: Card3D = card_nodes[data]
			card_nodes.erase(data)
			old_card.queue_free()

	var count := current_hand.size()

	for i in range(count):
		var data: CardData = current_hand[i]

		if not card_nodes.has(data):
			continue

		var card: Card3D = card_nodes[data]

		var offset := float(i) - float(count - 1) / 2.0

		var target_position := cards_container.to_local(
			hand_anchor.global_position
		)

		target_position += Vector3(
			offset * CARD_SPACING,
			0.0,
			abs(offset) * 0.06
		)

		var target_rotation := Vector3(
			0.0,
			deg_to_rad(-offset * CARD_FAN_ANGLE),
			0.0
		)

		card.set_home_transform(
			target_position,
			target_rotation
		)

		var selected := round_manager.selected_cards.has(data)

		card.set_selected(selected)

		if not selected:
			card.animate_to(
				target_position,
				target_rotation,
				0.3
			)


func _on_card_clicked(card: Card3D) -> void:
	if is_animating:
		return

	if round_manager.round_state != "playing":
		return

	round_manager.toggle_card_selection(card.card_data)

	_sync_hand()
	_update_hud()


func _on_play_pressed() -> void:
	shot_clock.pause()
	if is_animating:
		return

	if round_manager.selected_cards.is_empty():
		return

	var preview := round_manager.get_hand_preview()

	if not preview.get("valid", false):
		return

	if round_manager.selected_cards.size() == 1 and run_manager.active_chip != null:
		var chip := run_manager.active_chip
		var card := round_manager.selected_cards[0]
		chip.apply_to_card(card, round_manager.deck)
		run_manager.active_chip = null
		juice.burst_at(play_zone.global_position, Color(1.0, 0.85, 0.2), 28)
		AudioManager.play_chip()
		if not round_manager.deck.hand.has(card):
			var destroyed_node: Card3D = card_nodes.get(card)
			if destroyed_node != null:
				CardFX.spawn_burn_ash(cards_container, destroyed_node.global_position)
			round_manager.selected_cards.erase(card)
			_sync_hand()
			_update_hud()
			return

	is_animating = true
	_update_button_states()

	var played_cards := round_manager.selected_cards.duplicate()

	var scoring_cards: Array = preview["scoring_cards"]

	var movement_tweens: Array[Tween] = []


	for i in range(played_cards.size()):
		var data: CardData = played_cards[i]

		if not card_nodes.has(data):
			continue

		var card: Card3D = card_nodes[data]

		var target_position := cards_container.to_local(
			play_zone.global_position
		)

		target_position += Vector3(
			(float(i) - float(played_cards.size() - 1) / 2.0) * 1.0,
			0.0,
			0.0
		)

		var target_rotation := Vector3.ZERO

		var tween := card.animate_to(
			target_position,
			target_rotation,
			0.4
		)

		movement_tweens.append(tween)


	_move_camera_to_scoring()


	if not movement_tweens.is_empty():
		await movement_tweens[0].finished


	for data in scoring_cards:
		if card_nodes.has(data):
			var card: Card3D = card_nodes[data]
			card.pulse_score()

			await get_tree().create_timer(0.12).timeout


	var result := round_manager.play_hand()

	if result.is_empty():
		is_animating = false
		_update_hud()
		return

	print(
		"Scored %d points. Total: %d"
		% [result["hand_score"], result["total_score"]]
	)

	SaveManager.record_hand_score(result["hand_score"])
	best_hand_score = maxi(best_hand_score, int(result["hand_score"]))
	for data in played_cards:
		if data.edition == CardData.Edition.GLASS and not round_manager.deck.discard_pile.has(data):
			var shattered_node: Card3D = card_nodes.get(data)
			if shattered_node != null:
				CardFX.spawn_shatter(cards_container, shattered_node.global_position)

	juice.celebrate_hand(play_zone.global_position, result["hand_score"])

	chip_stack.update_score(round_manager.score)


	var exit_tweens: Array[Tween] = []

	for data in played_cards:
		if not card_nodes.has(data):
			continue

		var card: Card3D = card_nodes[data]

		var exit_position := card.position + Vector3(0.0, 0.5, -3.0)
		var exit_rotation := card.rotation + Vector3(0.0, 0.0, 0.4)

		var tween := card.animate_to(
			exit_position,
			exit_rotation,
			0.3
		)

		exit_tweens.append(tween)

	if not exit_tweens.is_empty():
		await exit_tweens[0].finished


	_sync_hand()


	await _return_camera()


	await _deal_hand()

	_update_hud()

	if round_manager.round_state != "playing":
		shot_clock.pause()
	if round_manager.round_state == "won":
		run_manager.complete_round(round_manager.hands_left)
		if run_manager.run_won:
			SaveManager.record_run_end(true)
			results_panel.show_results(true, run_manager.current_round, best_hand_score, run_manager.owned_curses.size(), run_manager.currency)
		else:
			shop_panel.open_shop()
	elif round_manager.round_state == "lost":
		run_manager.mark_run_lost()
		SaveManager.record_run_end(false)
		results_panel.show_results(false, run_manager.current_round, best_hand_score, run_manager.owned_curses.size(), run_manager.currency)


func _on_discard_pressed() -> void:
	shot_clock.pause()
	if is_animating:
		return

	if round_manager.selected_cards.is_empty():
		return

	is_animating = true
	_update_button_states()

	var discarded_cards := round_manager.selected_cards.duplicate()

	var discard_tweens: Array[Tween] = []

	for data in discarded_cards:
		if not card_nodes.has(data):
			continue

		var card: Card3D = card_nodes[data]

		var target_position := card.position + Vector3(0.0, 0.4, -3.0)

		var tween := card.animate_to(
			target_position,
			card.rotation + Vector3(0.0, 0.0, 0.5),
			0.3
		)

		discard_tweens.append(tween)

	if not discard_tweens.is_empty():
		await discard_tweens[0].finished

	round_manager.discard_selected()

	_sync_hand()

	await _deal_hand()

	_update_hud()



func _on_restart_pressed() -> void:
	shot_clock.pause()
	if is_animating:
		return

	is_animating = true

	for data in card_nodes.keys():
		var card: Card3D = card_nodes[data]
		card.queue_free()

	card_nodes.clear()

	round_manager.restart_round()
	loaded_dice.reset_round()
	floor_theme.apply_for_round(run_manager.current_round)
	modifiers_bar.refresh(run_manager.owned_curses, run_manager.owned_vouchers)
	SaveManager.record_round_reached(run_manager.current_round)

	chip_stack.update_score(0)

	await _return_camera()

	_update_hud()

	await _play_boss_intro()
	await _deal_hand()


func _on_shop_next_round() -> void:
	if not run_manager.can_continue():
		return

	is_animating = true
	for data in card_nodes.keys():
		var card: Card3D = card_nodes[data]
		card.queue_free()
	card_nodes.clear()

	run_manager.advance_round()
	round_manager.owned_vouchers = run_manager.owned_vouchers
	round_manager.start_round(
		run_manager.get_target_score(),
		run_manager.owned_curses
	)
	_check_boss_debt()
	loaded_dice.reset_round()
	floor_theme.apply_for_round(run_manager.current_round)
	modifiers_bar.refresh(run_manager.owned_curses, run_manager.owned_vouchers)
	SaveManager.record_round_reached(run_manager.current_round)
	chip_stack.update_score(0)
	_update_hud()
	await _play_boss_intro()
	await _deal_hand()



func _on_shot_clock_expired() -> void:
	if round_manager.round_state != "playing":
		return
	round_manager.hands_left = maxi(0, round_manager.hands_left - 1)
	dealer.react_slam()
	round_manager._check_round_end()
	_update_hud()
	if round_manager.round_state == "lost":
		run_manager.mark_run_lost()
		SaveManager.record_run_end(false)
		results_panel.show_results(false, run_manager.current_round, best_hand_score, run_manager.owned_curses.size(), run_manager.currency)

func _on_play_again_requested() -> void:
	if is_animating:
		return
	is_animating = true
	for data in card_nodes.keys():
		card_nodes[data].queue_free()
	card_nodes.clear()
	best_hand_score = 0
	run_manager.start_run()
	round_manager.owned_vouchers = run_manager.owned_vouchers
	round_manager.start_round(run_manager.get_target_score(), run_manager.owned_curses)
	_check_boss_debt()
	loaded_dice.reset_round()
	floor_theme.apply_for_round(run_manager.current_round)
	modifiers_bar.refresh(run_manager.owned_curses, run_manager.owned_vouchers)
	SaveManager.record_round_reached(run_manager.current_round)
	chip_stack.update_score(0)
	_update_hud()
	await _play_boss_intro()
	await _deal_hand()

func _check_boss_debt() -> void:
	if run_manager.active_boss == null or run_manager.debt == null:
		return
	if run_manager.debt.check_boss_deadline(run_manager.current_round):
		round_manager.hands_left = maxi(0, round_manager.hands_left - 1)
		dealer.react_slam()

func _on_dice_rolled(result_text: String, bonus_chips: int, bonus_mult: int, suspicion_delta: int) -> void:
	preview_label.text = result_text
	round_manager.bonus_chips += bonus_chips
	round_manager.bonus_mult += bonus_mult
	round_manager.rigged._add_suspicion(suspicion_delta)

func _move_camera_to_scoring() -> void:
	if camera_tween and camera_tween.is_valid():
		camera_tween.kill()

	camera_tween = create_tween()
	camera_tween.set_parallel(true)
	camera_tween.set_trans(Tween.TRANS_CUBIC)
	camera_tween.set_ease(Tween.EASE_OUT)

	camera_tween.tween_property(
		camera,
		"position",
		camera_rest_position + Vector3(0.0, -1.0, -2.0),
		0.5
	)

	camera_tween.tween_property(
		camera,
		"rotation",
		camera_rest_rotation + Vector3(deg_to_rad(-5.0), 0.0, 0.0),
		0.5
	)


func _return_camera() -> void:
	if camera_tween and camera_tween.is_valid():
		camera_tween.kill()

	camera_tween = create_tween()
	camera_tween.set_parallel(true)
	camera_tween.set_trans(Tween.TRANS_CUBIC)
	camera_tween.set_ease(Tween.EASE_OUT)

	camera_tween.tween_property(
		camera,
		"position",
		camera_rest_position,
		0.4
	)

	camera_tween.tween_property(
		camera,
		"rotation",
		camera_rest_rotation,
		0.4
	)

	await camera_tween.finished



func _update_hud() -> void:
	round_label.text = "Round %d / %d" % [run_manager.current_round, run_manager.max_rounds]
	score_label.text = "Score: %d" % round_manager.score

	target_label.text = "Target: %d" % round_manager.target_score

	hands_label.text = "Hands: %d" % round_manager.hands_left

	discards_label.text = "Discards: %d" % round_manager.discards_left

	match round_manager.round_state:
		"won":
			preview_label.text = "ROUND WON!"

		"lost":
			preview_label.text = "ROUND LOST! Press Restart."

		_:
			_update_preview()

	_update_curses_bar()
	_update_button_states()


func _update_curses_bar() -> void:
	for child in curses_bar.get_children():
		child.queue_free()
	for curse in round_manager.curse_manager.active_curses:
		var lbl := Label.new()
		lbl.text = "[%s]" % curse.title
		lbl.tooltip_text = curse.description
		lbl.mouse_filter = Control.MOUSE_FILTER_PASS
		curses_bar.add_child(lbl)


func _update_preview() -> void:
	var result := round_manager.get_hand_preview()

	if not result["valid"]:
		preview_label.text = "Select cards to play."
		return

	var hand_name: String = HAND_NAMES.get(
		result["type"],
		"Invalid"
	)

	preview_label.text = "%s | Chips: %d | Mult: x%d" % [
		hand_name,
		result.get("chips", result["base_chips"]),
		result.get("mult", result["base_mult"]),
	]


func _update_button_states() -> void:
	var playing := round_manager.round_state == "playing"
	var no_selection := round_manager.selected_cards.is_empty()

	play_button.disabled = (
		is_animating
		or not playing
		or no_selection
	)

	discard_button.disabled = (
		is_animating
		or not playing
		or no_selection
		or round_manager.discards_left <= 0
	)

	restart_button.disabled = is_animating

func _on_stash_pressed() -> void:
	if is_animating:
		return
	if round_manager.stash_selected_to_sleeve():
		_sync_hand()
		_update_hud()

func _refresh_sleeve_ui(sleeve_cards: Array[CardData]) -> void:
	for child in sleeve_container.get_children():
		child.queue_free()
	for i in range(sleeve_cards.size()):
		var card := sleeve_cards[i]
		var btn := Button.new()
		btn.text = "Swap: %s" % str(card.rank)
		btn.pressed.connect(func() -> void:
			if not is_animating and round_manager.swap_selected_with_sleeve(i):
				_sync_hand()
				_update_hud()
		)
		sleeve_container.add_child(btn)
