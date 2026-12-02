@icon ("res://addons/at-icons/node/arrows_clockwise.svg")
class_name TurnManager
extends Node
## This class controls the turns for the game.
##

## Used to signal when it's a new [Player]s turn and whose.
signal new_current_player(id: int)

const NO_ONE: int = -1

## The ID of each player, in order of turn direction.
var players: Array[int]

## The ID of the player whose turn it is.
var current_player_idx: int = 0


## Returns true if it is the player with ID [param id] turn.
func is_turn(id: int) -> bool:
	if current_player_idx == NO_ONE:
		return false 
		
	print(players[current_player_idx])
	return id == players[current_player_idx]


## Randomise which players turn it is.
func randomise_turn() -> void:
	current_player_idx = randi_range(0, len(players) - 1)
	var current_player_id: int = players[current_player_idx]
	new_current_player.emit(current_player_id)


## Move to the next player.
func next_turn() -> void:
	print("next turn")
	current_player_idx = (current_player_idx + 1) % len(players)
	var current_player_id: int = players[current_player_idx]
	new_current_player.emit(current_player_id)


## Move game to state where it's no ones turn.
func no_ones_turn() -> void:
	current_player_idx = NO_ONE
	new_current_player.emit(NO_ONE)
