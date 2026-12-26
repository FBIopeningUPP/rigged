class_name DebtManager
extends Node

signal debt_changed(owed: int, due_round: int)
signal debt_defaulted(penalty_text: String)
signal debt_repaid()

const LOAN_AMOUNT := 15
const LOAN_INTEREST := 5
const DEFAULT_INTEREST_PENALTY := 3

var amount_owed: int = 0
var due_round: int = 0

func reset_run() -> void:
	amount_owed = 0
	due_round = 0
	debt_changed.emit(amount_owed, due_round)

func has_debt() -> bool:
	return amount_owed > 0

func take_loan(current_round: int) -> int:
	if has_debt():
		return 0
	amount_owed = LOAN_AMOUNT + LOAN_INTEREST
	var remainder := current_round % 3 
	due_round = current_round + (3 - remainder if remainder != 0 else 3)
	debt_changed.emit(amount_owed, due_round)
	return LOAN_AMOUNT

func repay_debt(currency: int) -> int:
	if not has_debt() or currency < amount_owed:
		return -1
	var reamining := currency - amount_owed
	amount_owed = 0
	due_round = 0
	debt_changed.emit(amount_owed, due_round)
	debt_repaid.emit()
	return reamining

func check_boss_deadline(current_round: int) -> bool:
	if not has_debt() or current_round < due_round:
		return false
	amount_owed += DEFAULT_INTEREST_PENALTY
	due_round = current_round + 3
	debt_changed.emit(amount_owed, due_round)
	debt_defaulted.emit("DEBT DEFAULT! -1 Hand & +$%d interest" % DEFAULT_INTEREST_PENALTY)
	return true
