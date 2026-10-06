@icon ("res://addons/at-icons/control/hand.svg")
class_name GolfHand
extends GridContainer

## [Array] to hold all [Card]s in a hand.
var cards: Array[Card] = []


func _ready() -> void:
	# remove the placeholder cards
	for card: Card in self.get_children():
		card.queue_free()


func add_card(card: Card, orientation: Card.Facing) -> void:
	cards.append(card)
	self.add_child(card)
	card.facing(orientation)
