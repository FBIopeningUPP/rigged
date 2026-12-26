extends CurseData

func _init() -> void:
	id = "last_stand"
	title = "Last Stand"
	description = "Your final hand doubles your Mult"
	cost = 4

func on_final_score(context: Dictionary) -> void:
	if int(context["hands_left"]) == 1:
		context["mult"] = int(context["mult"]) * 2
