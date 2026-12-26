class_name RiggedManager
extends Node

signal suspicion_changed(new_value: int)
signal caught_cheating(penalty_test: String)
signal sleeve_updated(sleeve_cards: Array[CardData])

const MAX_SLEEVE := 2
const MAX_SUSPICION := 100
const SWAP_SUSPICION_COST := 35

var sleeve: Array[CardData] = []
var suspicion: int = 0

func reset_round() -> void:
	suspicion = maxi(0, suspicion - 25)
	suspicion_changed.emit(suspicion)

func reset_run() -> void:
	sleeve.clear()
	suspicion = 0
	sleeve_updated.emit(sleeve)
	suspicion_changed.emit(suspicion)

func stash_card(card: CardData, hand: Array[CardData]) -> bool:
	if card == null or sleeve.size() >= MAX_SLEEVE:
		return false
	if not hand.has(card):
		return false
	hand.erase(card)
	sleeve.append(card)
	sleeve_updated.emit(sleeve)
	_add_suspicion(20)
	return true
	
func swap_with_sleeve(sleeve_index: int, hand_card: CardData, hand: Array[CardData]) -> bool:
	if sleeve_index < 0 or sleeve_index >= sleeve.size():
		return false
	if hand_card == null or not hand.has(hand_card):
		return false
		
	var sleeve_card := sleeve[sleeve_index]
	var hand_idx := hand.find(hand_card)
	
	hand[hand_idx] = sleeve_card
	sleeve[sleeve_index] = hand_card
	
	sleeve_updated.emit(sleeve)
	_add_suspicion(SWAP_SUSPICION_COST)
	return true

func _add_suspicion(amount: int) -> void:
	suspicion = clampi(suspicion + amount, 0, MAX_SUSPICION)
	suspicion_changed.emit(suspicion)
	if suspicion >= MAX_SUSPICION:
		suspicion = 40
		suspicion_changed.emit(suspicion)
		caught_cheating.emit("CAUGHT! -1 Hand")
