extends Node

enum Stake {
	STANDARD,
	HIGH_STAKES,
	NO_MERCY,
	BLOOD_MOON,
}

var selected_stake: Stake = Stake.STANDARD
var endless_mode: bool = false
var selected_deck: DeckPreset.Preset = DeckPreset.Preset.STANDARD

func get_stake_name(stake: Stake = selected_stake) -> String:
	match stake:
		Stake.HIGH_STAKES:
			return "High Stakes (x1.4 Target)"
		Stake.NO_MERCY:
			return "No Mercy (x1.6 Target, -1 Discard)"
		Stake.BLOOD_MOON:
			return "Blood Moon (x2.0 Target, -1 Hand, $2 Start)"
	return "Standard"

func get_target_multiplier() -> float:
	match selected_stake:
		Stake.HIGH_STAKES:
			return 1.4
		Stake.NO_MERCY:
			return 1.6
		Stake.BLOOD_MOON:
			return 2
	return 1

func get_hand_penalty() -> int:
	return 1 if selected_stake == Stake.BLOOD_MOON else 0

func get_discard_penalty() -> int:
	var penalty := 1 if selected_stake == Stake.NO_MERCY else 0
	if selected_deck == DeckPreset.Preset.HIGH_ROLLER:
		penalty += 1
	return penalty

func get_starting_cash() -> int:
	if selected_deck == DeckPreset.Preset.HIGH_ROLLER:
		return 12
	return 2 if selected_stake == Stake.BLOOD_MOON else 4

func is_run_won(round_number: int, max_rounds: int) -> bool:
	if endless_mode:
		return false
	return round_number >= max_rounds
