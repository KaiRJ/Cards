@icon ("res://addons/at-icons/control/hand.svg")
class_name GolfHand
extends GridContainer

## Used to signal that this [GolfHand] is in an end game state.
signal entered_game_over_state

## [Array] to hold all [Card]s in a hand.
var cards: Array[Card] = []


func _ready() -> void:
	# remove the placeholder cards
	for card: Card in self.get_children():
		card.queue_free()


## Add [Card] to hand in a specific orientation.
func add_card(card: Card, orientation: Card.Facing) -> void:
	cards.append(card)
	self.add_child(card)
	card.face(orientation)


## Remove [Card]s in column if all are of same value.
func check_for_full_column() -> void:
	var rows: int = ceil(float(len(cards)) / float(self.columns))
	for col: int in range(self.columns):
		var cards_in_row: Array[Card] = []
		for row: int in range(rows):
			var idx: int = col + (rows * row)
			if idx > len(cards):
				return

			var card: Card = cards[idx]
			if card.facing == Card.Facing.UP:
				cards_in_row.append(card)

		# only check if full row revealed
		if len(cards_in_row) != rows:
			continue

		var all_equal: bool = cards_in_row.all(
			func(card: Card) -> bool: return card.value == cards_in_row.front().value)
		if all_equal:
			for card: Card in cards_in_row:
				card.face(Card.Facing.HIDDEN)


## Check if this player has revealed all their [Card]s, signalling the end game.
func check_for_end_game() -> void:
	for card: Card in cards:
		if card.facing == Card.Facing.DOWN:
			return
	entered_game_over_state.emit()


## Get the total score of this hand.
func get_score() -> int:
	var score: int = 0
	for card: Card in cards:
		if card.facing != card.Facing.HIDDEN:
			card.face(card.Facing.UP)
			score += card.value
	return score
