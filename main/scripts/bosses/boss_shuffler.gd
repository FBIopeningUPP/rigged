extends BossData

func _init() -> void:
	id = "shuffler"
	title = "The shuffler"
	description = "No discrads this round. Target score increased by 50%"
	target_multiplier = 1.5

func on_round_start(round_manager: RoundManager) -> void:
	round_manager.discards_left = 0
