extends Control

signal next_round_requested

const REROLL_COST := 2
const OFFER_COUNT := 3

@onready var currency_label: Label = $CenterContainer/PanelContainer/Main/CurrencyLabel
@onready var offers_container: HBoxContainer = $CenterContainer/PanelContainer/Main/Offers
@onready var reroll_button: Button = $CenterContainer/PanelContainer/Main/Buttons/RerollButton
@onready var next_round_button: Button = $CenterContainer/PanelContainer/Main/Buttons/NextRoundButton
@onready var loan_button: Button = $CenterContainer/PanelContainer/Main/Buttons/LoanButton
@onready var repay_button: Button = $CenterContainer/PanelContainer/Main/Buttons/RepayButton

var run_manager: RunManager
var current_offers: Array[CurseData] = []
var transitioning: bool = false

func _ready() -> void:
	reroll_button.pressed.connect(_on_reroll_pressed)
	next_round_button.pressed.connect(_on_next_round_pressed)
	loan_button.pressed.connect(_on_loan_pressed)
	repay_button.pressed.connect(_on_repay_pressed)

func setup(manager: RunManager) -> void:
	run_manager = manager
	refresh_shop()

func open_shop() -> void:
	transitioning = false
	next_round_button.disabled = false
	visible = true
	refresh_shop()

func refresh_shop() -> void:
	if run_manager == null:
		return
	
	currency_label.text = "Money: $" + str(run_manager.currency)
	for child in offers_container.get_children():
		child.queue_free()
	current_offers.clear()
	var available: Array[CurseData] = []
	for curse in CurseRegistry.get_all_curses():
		var already_owned := false
		for owned in run_manager.owned_curses:
			if owned.id == curse.id:
				already_owned = true
				break
		if not already_owned:
			available.append(curse)
	available.shuffle()
	var offer_count := mini(OFFER_COUNT, available.size())
	for i in range(offer_count):
		current_offers.append(available[i])
		_create_offer_card(available[i])
	reroll_button.disabled = run_manager.currency < REROLL_COST or available.is_empty()
	next_round_button.text = "Next Round" if run_manager.can_continue() else "Finish Run"
	loan_button.disabled = run_manager.debt == null or run_manager.debt.has_debt()
	repay_button.disabled = run_manager.debt == null or not run_manager.debt.has_debt() or run_manager.currency < run_manager.debt.amount_owed
	
	var avail_vouchers: Array[VoucherData] = []
	for v in VoucherData.create_pool():
		var has_v := false
		for owned in run_manager.owned_vouchers:
			if owned.id == v.id:
				has_v = true
				break
		if not has_v:
			avail_vouchers.append(v)
	if not avail_vouchers.is_empty():
		avail_vouchers.shuffle()
		var v := avail_vouchers[0]
		var v_btn := Button.new()
		v_btn.text = "Voucher: %s ($%d)" % [v.title, v.cost]
		v_btn.tooltip_text = v.description
		v_btn.disabled = run_manager.currency < v.cost
		v_btn.pressed.connect(func() -> void:
			if not transitioning and run_manager.buy_voucher(v):
				AudioManager.play_chip()
				refresh_shop()
		)
		offers_container.add_child(v_btn)
	
	var chip_pool := RiggedChipData.create_pool()
	chip_pool.shuffle()
	var chip := chip_pool[0]
	var c_btn := Button.new()
	c_btn.text = "Chip: %s ($%d)" % [chip.title, chip.cost]
	c_btn.tooltip_text = chip.description
	c_btn.disabled = run_manager.currency < chip.cost or run_manager.active_chip != null
	c_btn.pressed.connect(func() -> void:
		if not transitioning and run_manager.currency >= chip.cost:
			run_manager.currency -= chip.cost
			run_manager.active_chip = chip
			AudioManager.play_chip()
			refresh_shop()
	)
	offers_container.add_child(c_btn)

func _create_offer_card(curse: CurseData) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(190, 220)
	var content := VBoxContainer.new()
	card.add_child(content)
	var title := Label.new()
	title.text = curse.title
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title)
	var description := Label.new()
	description.text = curse.description
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(description)
	var cost_label := Label.new()
	cost_label.text = "Cost: $" + str(curse.cost)
	content.add_child(cost_label)
	var buy_button := Button.new()
	buy_button.text = "Buy"
	buy_button.disabled = run_manager.currency < curse.cost
	buy_button.pressed.connect(_on_buy_pressed.bind(curse, buy_button))
	content.add_child(buy_button)
	offers_container.add_child(card)
	
func _on_buy_pressed(curse: CurseData, button: Button) -> void:
	if transitioning or button.disabled:
		return
	button.disabled = true
	if run_manager.buy_curse(curse):
		SaveManager.unlock_curse(curse.id)
		refresh_shop()

func _on_reroll_pressed() -> void:
	if transitioning or run_manager.currency < REROLL_COST:
		return
	
	run_manager.currency -= REROLL_COST
	refresh_shop()

func _on_loan_pressed() -> void:
	if transitioning or run_manager == null or run_manager.debt == null:
		return
	run_manager.currency += run_manager.debt.take_loan(run_manager.current_round)
	refresh_shop()

func _on_repay_pressed() -> void:
	if transitioning or run_manager == null or run_manager.debt == null:
		return
	var remaining := run_manager.debt.repay_debt(run_manager.currency)
	if remaining >= 0:
		run_manager.currency = remaining
	refresh_shop()

func _on_next_round_pressed() -> void:
	if transitioning:
		return
	transitioning = true
	reroll_button.disabled = true
	next_round_button.disabled = true
	visible = false
	next_round_requested.emit()
