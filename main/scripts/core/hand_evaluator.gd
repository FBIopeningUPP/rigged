class_name HandEvaluator
extends RefCounted

static func evaluate(cards: Array[CardData]) -> Dictionary:
	if cards.is_empty() or cards.size() > 5:
		return _make_result(HandType.Type.INVALID, [])
	var rank_counts: Dictionary = {}
	var suit_counts: Dictionary = {}
	var ranks: Array[int] = []
	for card in cards:
		if card == null:
			return _make_result(HandType.Type.INVALID, [])
		rank_counts[card.rank] = rank_counts.get(card.rank, 0) + 1
		suit_counts[card.suit] = suit_counts.get(card.suit, 0) + 1
		if not ranks.has(card.rank):
			ranks.append(card.rank)
	ranks.sort()
	
	var pairs: Array[int] = []
	var three_rank: int = -1
	var four_rank: int = -1
	
	for rank in rank_counts:
		var amount: int = rank_counts[rank]
		if amount == 4:
			four_rank = rank
		elif amount == 3:
			three_rank = rank
		elif amount == 2:
			pairs.append(rank)
	pairs.sort()
	
	var is_flush: bool = false
	var is_straight: bool = false
	
	if cards.size() == 5:
		for suit in suit_counts:
			if suit_counts[suit] == 5:
				is_flush = true
		is_straight = _is_straight(ranks)
	
	if is_flush and is_straight:
		return _make_result(HandType.Type.STRAIGHT_FLUSH, cards)
	
	if four_rank != -1:
		return _make_result(
			HandType.Type.FOUR_OF_A_KIND,
			_get_cards_of_rank(cards, four_rank)
		)
	
	if cards.size() == 5 and three_rank != -1 and pairs.size() == 1:
		return _make_result(HandType.Type.FULL_HOUSE, cards)
	
	if is_flush:
		return _make_result(HandType.Type.FLUSH, cards)
	
	if is_straight:
		return _make_result(HandType.Type.STRAIGHT, cards)
	
	if three_rank != -1:
		return _make_result(
			HandType.Type.THREE_OF_A_KIND,
			_get_cards_of_rank(cards, three_rank)
		)
	
	if pairs.size() >= 2:
		var scoring_cards: Array[CardData] = []
		scoring_cards.append_array(_get_cards_of_rank(cards, pairs[-1]))
		scoring_cards.append_array(_get_cards_of_rank(cards, pairs[-2]))
		return _make_result(HandType.Type.TWO_PAIR, scoring_cards)
	
	if pairs.size() == 1:
		return _make_result(
			HandType.Type.PAIR,
			_get_cards_of_rank(cards, pairs[0])
		)
	
	var highest_rank: int = ranks[-1]
	return _make_result(
		HandType.Type.HIGH_CARD,
		_get_cards_of_rank(cards, highest_rank)
	)

static func _is_straight(ranks: Array[int]) -> bool:
	if ranks.size() != 5:
		return false
	if ranks == [2, 3, 4, 5, 14]:
		return true
	for i in range(1, ranks.size()):
		if ranks[i] != ranks[i - 1] + 1:
			return false
	return true

static func _get_cards_of_rank(
	cards: Array[CardData],
	target_rank: int
) -> Array[CardData]:
	var matching_cards: Array[CardData] = []
	for card in cards:
		if card.rank == target_rank:
			matching_cards.append(card)
	return matching_cards
static func _make_result(
	type: int,
	scoring_cards: Array[CardData]
) -> Dictionary:
	var stats: Dictionary = HandType.get_base_stats(type)
	return {
		"valid": type != HandType.Type.INVALID,
		"type": type,
		"base_chips": stats["chips"],
		"base_mult": stats["mult"],
		"scoring_cards": scoring_cards
	}
