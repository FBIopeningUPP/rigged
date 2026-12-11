class_name CurseRegistry
extends RefCounted

const CURSE_SCRIPTS: Array[Script] = [
	preload("res://scripts/curses/impl/curse_double_or_nothing.gd"),
	preload("res://scripts/curses/impl/curse_number_crunch.gd"),
	preload("res://scripts/curses/impl/curse_anti_royalty.gd"),
	preload("res://scripts/curses/impl/curse_echo_hand.gd"),
	preload("res://scripts/curses/impl/curse_upside_down.gd"),
	
	preload("res://scripts/curses/impl/curse_blood_money.gd"),
	preload("res://scripts/curses/impl/curse_spadework.gd"),
	preload("res://scripts/curses/impl/curse_diamond_edge.gd"),
	preload("res://scripts/curses/impl/curse_clubbing.gd"),
	preload("res://scripts/curses/impl/curse_even_steven.gd"),
	preload("res://scripts/curses/impl/curse_oddball.gd"),
	preload("res://scripts/curses/impl/curse_ace_in_the_hole.gd"),
	preload("res://scripts/curses/impl/curse_royal_tax.gd"),
	
	preload("res://scripts/curses/impl/curse_pair_pressure.gd"),
	preload("res://scripts/curses/impl/curse_threes_a_crowd.gd"),
	preload("res://scripts/curses/impl/curse_straight_shooter.gd"),
	preload("res://scripts/curses/impl/curse_flush_rush.gd"),
	preload("res://scripts/curses/impl/curse_high_roller.gd"),
	
	preload("res://scripts/curses/impl/curse_last_stand.gd"),
	preload("res://scripts/curses/impl/curse_hoarder.gd")
]

static func get_all_curses() -> Array[CurseData]:
	var curses: Array[CurseData] = []
	for curse_script in CURSE_SCRIPTS:
		var curse := curse_script.new() as CurseData
		curses.append(curse)
		
	return curses
