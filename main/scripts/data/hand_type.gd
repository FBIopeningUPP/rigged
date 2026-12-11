class_name HandType
extends RefCounted

enum Type {
	INVALID = -1,
	HIGH_CARD,
	PAIR,
	TWO_PAIR,
	THREE_OF_A_KIND,
	STRAIGHT,
	FLUSH,
	FULL_HOUSE,
	FOUR_OF_A_KIND,
	STRAIGHT_FLUSH
}

static func get_base_stats(type: int) -> Dictionary:
	match type:
		Type.HIGH_CARD:
			return {"chips": 5, "mult": 1}
		Type.PAIR:
			return {"chips": 10, "mult": 2}
		Type.TWO_PAIR:
			return {"chips": 20, "mult": 2}
		Type.THREE_OF_A_KIND:
			return {"chips": 30, "mult": 3}
		Type.STRAIGHT:
			return {"chips": 30, "mult": 4}
		Type.FLUSH:
			return {"chips": 35, "mult": 4}
		Type.FULL_HOUSE:
			return {"chips": 40, "mult": 4}
		Type.FOUR_OF_A_KIND:
			return {"chips": 60, "mult": 7}
		Type.STRAIGHT_FLUSH:
			return {"chips": 100, "mult": 8}
	return {"chips": 0, "mult": 0}
