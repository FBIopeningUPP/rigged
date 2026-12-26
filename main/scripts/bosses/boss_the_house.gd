extends BossData

func _init() -> void:
	id = "the_house"
	title = "The House"
	description = "Double target score. One fewer hand. Play at least 4 cards"
	target_multiplier = 2
	minimum_cards = 4

func on_round_start(round_manager: RoundManager) -> void:
	round_manager.hands_left = maxi(0, round_manager.hands_left - 1)
