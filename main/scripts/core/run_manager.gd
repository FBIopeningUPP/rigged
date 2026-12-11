class_name RunManager
extends Node

const STARTING_CURRENCY := 4
const MAX_ROUNDS := 8

const ROUND_TARGETS: Array[int] = [
	300, 450, 700, 1000,
	1400, 1900, 2500, 3200
]

var current_round: int = 1
var max_rounds: int = MAX_ROUNDS
var currency: int = STARTING_CURRENCY

var owned_curses: Array[CurseData] = []
var round_reward_paid: bool = false
var curreny: int = STARTING_CURRENCY

func start_run() -> void:
	current_round = 1
	currency = STARTING_CURRENCY
	owned_curses.clear()
	round_reward_paid = false

func get_target_score() -> int:
	var index := clampi(current_round - 1, 0, ROUND_TARGETS.size() - 1)
	return ROUND_TARGETS[index]

func complete_round(unused_hands: int) -> void:
	if round_reward_paid:
		return
	currency += 5 + maxi(unused_hands, 0)
	round_reward_paid = true

func buy_curse(curse: CurseData) -> bool:
	if curse == null:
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
	return current_round < max_rounds

func advance_round() -> void:
	if not can_continue():
		return 
	current_round += 1
	round_reward_paid = false
