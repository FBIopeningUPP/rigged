class_name VoucherData
extends Resource

enum Kind {
	EXTRA_HAND,
	EXTRA_DISCARD,
	INTEREST_BOOST,
	COLD_BLOODED,
	BIG_SLEEVE,
}

@export var id: String = ""
@export var title: String = ""
@export_multiline var description: String = ""
@export var cost: int = 10
@export var kind: Kind = Kind.EXTRA_HAND

static func create_pool() -> Array[VoucherData]:
	var list: Array[VoucherData] = []
	var defs := [
		["extra_hand", "Loaded Shoe", "Permanently gain +1 Hand every round.", 10, Kind.EXTRA_HAND],
		["extra_discard", "Fast Fold", "Permanently gain +1 Discard every round.", 10, Kind.EXTRA_DISCARD],
		["interest_boost", "VIP Tab", "Earn +$3 bonus cash after every round won.", 9, Kind.INTEREST_BOOST],
		["cold_blooded", "Poker Face", "Cheating raises 10% less Suspicion.", 8, Kind.COLD_BLOODED],
		["big_sleeve", "Deep Coat", "Hold +1 extra card in your Sleeve Stash.", 9, Kind.BIG_SLEEVE],
	]
	
	for d in defs:
		var v := VoucherData.new()
		v.id = d[0]
		v.title = d[1]
		v.description = d[2]
		v.cost = d[3]
		v.kind = d[4]
		list.append(v)
	return list

static func count_kind(vouchers: Array[VoucherData], target: Kind) -> int:
	var total := 0
	for v in vouchers:
		if v != null and v.kind == target:
			total += 1
	return total
