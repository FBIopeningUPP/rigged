
class_name RunManager
extends Node

const STARTING_CURRENCY := 4
const MAX_ROUNDS := 9

const ROUND_TARGETS: Array[int] = [
	200, 340, 520, 760, 1050,
	1400, 1850, 2400, 3100
]

var current_round: int = 1
var max_rounds: int = MAX_ROUNDS
var currency: int = STARTING_CURRENCY

var owned_curses: Array[CurseData] = []
var owned_vouchers: Array[VoucherData] = []
var active_boss: BossData

var round_reward_paid: bool = false
var run_won: bool = false
var run_lost: bool = false
var debt: DebtManager
var active_chip: RiggedChipData

func _ready() -> void:
	debt = DebtManager.new()
	add_child(debt)


func start_run() -> void:
	current_round = 1
	currency = GameConfig.get_starting_cash()
	owned_curses.clear()
	owned_vouchers.clear()

	active_boss = null
	round_reward_paid = false
	run_won = false
	run_lost = false
	if debt != null:
		debt.reset_run()


func get_target_score() -> int:
	var index := clampi(current_round - 1, 0, ROUND_TARGETS.size() - 1)
	var target := ROUND_TARGETS[clampi(current_round - 1, 0, ROUND_TARGETS.size() - 1)]
	if current_round > ROUND_TARGETS.size():
		target = roundi(target * pow(1.45, current_round - ROUND_TARGETS.size()))

	active_boss = BossRegistry.get_boss(current_round)

	if active_boss != null:
		target = roundi(target * active_boss.target_multiplier)

	target = roundi(target * GameConfig.get_target_multiplier())

	return target


func complete_round(unused_hands: int) -> void:
	if round_reward_paid:
		return

	currency += 5 + maxi(unused_hands, 0) + 3 * VoucherData.count_kind(owned_vouchers, VoucherData.Kind.INTEREST_BOOST)
	round_reward_paid = true

	if GameConfig.is_run_won(current_round, max_rounds):
		run_won = true


func mark_run_lost() -> void:
	run_lost = true


func buy_curse(curse: CurseData) -> bool:
	if curse == null or run_won or run_lost:
		return false

	if currency < curse.cost:
		return false

	for owned in owned_curses:
		if owned.id == curse.id:
			return false

	currency -= curse.cost
	owned_curses.append(curse)
	return true


func can_continue() -> bool:
	var within_limit := GameConfig.endless_mode or current_round < max_rounds
	return within_limit and not run_won and not run_lost


func advance_round() -> void:
	if not can_continue():
		return

	current_round += 1
	round_reward_paid = false
	active_boss = null


func buy_voucher(voucher: VoucherData) -> bool:
	if voucher == null or run_won or run_lost:
		return false
	if currency < voucher.cost:
		return false
	for owned in owned_vouchers:
		if owned.id == voucher.id:
			return false
	currency -= voucher.cost
	owned_vouchers.append(voucher)
	return true
