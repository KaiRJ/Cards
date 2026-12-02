@icon ("res://addons/at-icons/node/golf_hole.svg")
class_name GolfManager
extends Node
## Manages the core gameplay logic for Golf, including card selection,
## executing player moves, and advancing turns.

## Emitted when the current player's turn is complete.
signal next_turn

## The different types of cards that can be selected during a turn.
enum Select {PLAYER_CARD, DECK_CARD, BIN_CARD}

## The [PlayerManager] for this game.
@export var player_manager: PlayerManager

## The [TurnManager] for this game.
@export var turn_manager: TurnManager

## The [EndGameManager] for this game.
@export var end_gamme_manager: EndGameManager

## The [Deck] for this game.
@export var deck: Deck

## The bin [Deck] for this game.
@export var bin: Deck

## The [Card] currently selected from a player's hand.
var player_card: Card

## Records the order in which cards are selected during a turn.
## Used to determine which game action to perform.
var selection_order: Array[Select] = []


## Executes the game action determined by [member selection_order].
## Advances to the next turn if the action completes the current turn.
@rpc("any_peer", "call_local", "reliable")
func run_state_machine() -> void:
	var turn_complete: bool = false

	if selection_order == [Select.PLAYER_CARD]:
		if player_card.facing == Card.Facing.UP:
			reset()
			return

		player_card.flip()
		turn_complete = true

	elif selection_order == [Select.DECK_CARD]:
		deck._top_card.flip()

	elif selection_order == [Select.DECK_CARD, Select.PLAYER_CARD]:
		bin.push_top(player_card)
		var deck_card: Card = deck.pop_top()
		player_card.copy_from_card(deck_card)
		player_card.face(Card.Facing.UP)
		turn_complete = true

	elif selection_order == [Select.DECK_CARD, Select.BIN_CARD]:
		var deck_card: Card = deck.pop_top()
		bin.push_top(deck_card)
		turn_complete = true

	elif selection_order == [Select.BIN_CARD, Select.PLAYER_CARD]:
		var temp_bin_card: Card = bin.pop_top()
		bin.push_top(player_card)
		player_card.copy_from_card(temp_bin_card)
		player_card.face(Card.Facing.UP)
		turn_complete = true

	elif selection_order == [Select.BIN_CARD, Select.DECK_CARD]:
		reset()

	if turn_complete:
		reset()
		next_turn.emit()


## Clears the current card selection and resets the selection order.
func reset() -> void:
	player_card = null
	selection_order = []


## Selects a card from a player's hand and processes the resulting game action.
## [param player_id] identifies the player.
## [param card_idx] specifies the index of the card in their hand.
@rpc("any_peer", "call_local", "reliable")
func select_card(player_id: int, card_idx: int) -> void:
	# can only select one card at a time
	if player_card != null:
		return

	selection_order.append(Select.PLAYER_CARD)
	player_card = player_manager.get_player_card(player_id, card_idx)
	run_state_machine()


## Selects the top card of the deck and processes the resulting game action.
@rpc("any_peer", "call_local", "reliable")
func select_deck() -> void:
	if deck.deck.is_empty():
		return

	selection_order.append(Select.DECK_CARD)
	run_state_machine()


## Selects the top card of the bin and processes the resulting game action.
## Selecting the bin again cancels the selection.
@rpc("any_peer", "call_local", "reliable")
func select_bin() -> void:
	# unselect bin card
	if selection_order == [Select.BIN_CARD]:
		reset()
		return

	selection_order.append(Select.BIN_CARD)
	run_state_machine()


func _on_player_card_selected(player_id: int, card_idx: int) -> void:
	if not turn_manager.is_turn(GameData.this_player_id):
		print()
		return

	select_card.rpc(player_id, card_idx)


func _on_deck_card_selected() -> void:
	if not turn_manager.is_turn(GameData.this_player_id):
		return

	select_deck.rpc()


func _on_bin_card_selected() -> void:
	if not turn_manager.is_turn(GameData.this_player_id):
		return

	select_bin.rpc()
