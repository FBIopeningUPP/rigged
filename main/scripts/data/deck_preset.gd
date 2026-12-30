class_name DeckPreset
extends Resource

enum Preset {
	STANDARD,
	ALL_RED,
	NEON_DECK,
	GLASS_CANON,
	HIGH_ROLLER
}

@export var preset: Preset = Preset.STANDARD
@export var title: String = ""
@export_multiline var description: String = ""

static func get_all() -> Array[DeckPreset]:
	var list: Array[DeckPreset] = []
	var defs := [
		[Preset.STANDARD, "Standard Deck", "Classic 52-card deck. Balanced and honest."],
		[Preset.ALL_RED, "Blook Deck", "Only Hearts & Diamonds. Flush Haven"],
		[Preset.NEON_DECK, "Neon Deck", "4 random cards start as Neon-Foil (+25 Chips)."],
		[Preset.GLASS_CANON, "Glass Cannon", "6 random cards start as Glass (x2 Mult, 50% shatter)."],
		[Preset.HIGH_ROLLER, "High-Rolled", "Start with $12 and 2 extra Aces, but -1 Discard."],
	]
	
	for d in defs:
		var p := DeckPreset.new()
		p.preset = d[0]
		p.title = d[1]
		p.description = d[2]
		list.append(p)
	return list

static func apply_to_deck(preset: Preset, deck: DeckManager) -> void:
	deck.build_standard_deck()
	
	match preset:
		Preset.ALL_RED:
			for card in deck.draw_pile:
				if card.suit == CardData.Suit.SPADES:
					card.suit = CardData.Suit.HEARTS
				elif card.suit == CardData.Suit.CLUBS:
					card.suit = CardData.Suit.DIAMONDS
		Preset.NEON_DECK:
			for i in range(mini(4, deck.draw_pile.size())):
				deck.draw_pile[i].edition = CardData.Edition.NEON_FOIL
		Preset.GLASS_CANON:
			for i in range(mini(6, deck.draw_pile.size())):
				deck.draw_pile[i].edition = CardData.Edition.GLASS
		Preset.HIGH_ROLLER:
			for i in range(2):
				var ace := CardData.new()
				ace.suit = CardData.Suit.SPADES if i == 0 else CardData.Suit.HEARTS
				ace.rank = CardData.Rank.ACE
				ace.edition = CardData.Edition.NEON_FOIL
				deck.draw_pile.append(ace)
	deck.draw_pile.shuffle()
