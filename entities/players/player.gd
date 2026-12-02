@icon ("res://addons/at-icons/control/human.svg")
class_name Player
extends Control
## Represents a player in the game and manages their hand of [Card]s.
## Handles card selection and forwards player-specific game events.

## Emitted when a card in this player's hand is selected.
## [param card_idx] is the index of the selected card in the hand.
signal card_selected(card_idx: int)

## Emitted when this player enters the game-over state.
## [param id] is the unique ID of the player.
signal entered_game_over_state(id: int)

## The unique ID used to identify this player in multiplayer actions.
var player_id: int = 0

## The name displayed for this player in the game.
var player_name: String = ""

## The [PlayerManager] responsible for managing this player.
@export var player_manager: PlayerManager

@onready var hand: GolfHand = %GolfHand
@onready var name_label: Label = %NameLabel


func _ready() -> void:
	hand.entered_game_over_state.connect(_on_game_over_state)


## Returns the total score of this player's hand.
func get_score() -> int:
	return hand.get_score()


## Adds a dealt card to this player's hand if delt to them.
## [param id] is the ID of the player receiving the card.
## [param card] is the card being dealt.
## [param orientation] determines whether the card is face-up or face-down.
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


func _on_game_over_state() -> void:
	entered_game_over_state.emit(player_id)
