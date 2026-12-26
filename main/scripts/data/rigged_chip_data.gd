class_name RiggedChipData
extends Resource

enum Effect {
	MAKE_NEON,
	MAKE_GLASS,
	MAKE_BURNED,
	DESTROY_CARD,
	UPGRADE_TO_ACE,
}

@export var id: String = ""
@export var title: String = ""
@export_multiline var description: String = ""
@export var cost: int = 4
@export var effect: Effect = Effect.MAKE_NEON

func apply_to_card(card: CardData, deck: DeckManager) -> bool:
	if card == null:
		return false
	match effect:
		Effect.MAKE_NEON:
			card.edition = CardData.Edition.NEON_FOIL
		Effect.MAKE_GLASS:
			card.edition = CardData.Edition.GLASS
		Effect.MAKE_BURNED:
			card.edition = CardData.Edition.BURNED
		Effect.UPGRADE_TO_ACE:
			card.rank = CardData.Rank.ACE
		Effect.DESTROY_CARD:
			deck.hand.erase(card)
	return true

static func create_pool() -> Array[RiggedChipData]:
	var pool: Array[RiggedChipData] = []
	var defs := [
		["neon_chip", "Neon Chip", "Turn 1 selected card Neon-Foil (+25 Chips)", 4, Effect.MAKE_NEON],
		["glass_ship", "Glass Chip", "Turn 1 selected card Glass (x2 Mult, 50% shatter)", 5, Effect.MAKE_GLASS],
		["burn_chip", "Burned Chip", "Turn 1 selected card Burned (x4 Mult)", 4, Effect.MAKE_BURNED],
		["ace_chip", "Ace Chip", "Promote 1 selected card into an Ace", 6, Effect.UPGRADE_TO_ACE],
		["shred_chip", "Shredder", "Permanently destroy 1 selected card from deck", 3, Effect.DESTROY_CARD],
	]
	
	for d in defs:
		var chip := RiggedChipData.new()
		chip.id = d[0]
		chip.title = d[1]
		chip.description = d[2]
		chip.cost = d[3]
		chip.effect = d[4]
		pool.append(chip)
	
	return pool
