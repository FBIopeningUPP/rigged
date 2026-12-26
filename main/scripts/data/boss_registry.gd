class_name BossRegistry
extends RefCounted

const BOSSES := {
	3: preload("res://scripts/bosses/boss_pit_boss.gd"),
	6: preload("res://scripts/bosses/boss_shuffler.gd"),
	9: preload("res://scripts/bosses/boss_the_house.gd")
}

static func get_boss(round_number: int) -> BossData:
	if not BOSSES.has(round_number):
		return null
	var boss_script: Script = BOSSES[round_number]
	return boss_script.new() as BossData
