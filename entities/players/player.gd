@icon ("res://addons/at-icons/control/human.svg")
class_name Player
extends Control
## The player scene manages all [Card]s in their [member hand].
## And applies game actions if their ID matches the [member player_id].
##

## Signal this players [Card] has been selected.
signal card_selected(card_idx: int)

## ID for multiplyer actions.
var player_id: int = 0

## TODO rename variable, true for the player for the client
var active_player: bool = false

## TODO
@export var player_manager: PlayerManager

@onready var hand: GolfHand = %GolfHand
@onready var name_label: Label = %NameLabel


## TODO
func _on_dealt_card(id: int, card: Card, orientation: Card.Facing) -> void:
	# Only accepts cards intented for this player.
	if id != player_id:
		return

	hand.add_card(card, orientation)

	# Make the card select-able if dealt to client player
	if player_id == player_manager.this_player_id:
		card.card_selected.connect(_on_card_selected)
	else:
		card._button.hide()



func _on_card_selected(card: Card) -> void:
	card_selected.emit(player_id, hand.cards.find(card))
