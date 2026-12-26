extends Node

const SAVE_PATH := "user://rigged_save.json"

var data: Dictionary = {
	"best_hand_score": 0,
	"highest_round": 1,
	"total_runs": 0,
	"total_wins": 0,
	"unlocked_curses": [],
}

func _ready() -> void:
	load_save()

func load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH): return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null: return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		for key in data.keys():
			if parsed.has(key):
				data[key] = parsed[key]

func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data, "\t"))

func record_hand_score(hand_score: int) -> bool:
	var is_new_record := hand_score > int(data["best_hand_score"])
	if is_new_record:
		data["best_hand_score"] = hand_score
		save_game()
	return is_new_record

func record_round_reached(round_number: int) -> void:
	if round_number > int(data["highest_round"]):
		data["highest_round"] = round_number
		save_game()

func record_run_end(won: bool) -> void:
	data["total_runs"] = int(data["total_runs"]) + 1
	if won:
		data["total_wins"] = int(data["total_wins"]) + 1
	save_game()

func unlock_curse(curse_id: String) -> void:
	var unlocked: Array = data["unlocked_curses"]
	if not unlocked.has(curse_id):
		unlocked.append(curse_id)
		data["unlocked_curses"] = unlocked
		save_game()
