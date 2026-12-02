@icon ("res://addons/at-icons/node/trophy.svg")
class_name EndGameManager
extends Node

@export var player_manager: PlayerManager
@export var turn_manager: TurnManager

## Signal that the current game has ended.
signal end_game

## The ID of the [Player] that ended the game.
var end_game_player_id: int = TurnManager.NO_ONE


func _ready() -> void:
	end_game.connect(_on_end_game)
	turn_manager.new_current_player.connect(_on_new_current_player)


func _on_end_game() -> void:
	print("Game has ended!")

	var winner: Player
	var current_best: int = 999
	for player: Player in player_manager.players:
		var player_score: int = player.get_score()
		print(player.player_name + " scored " + str(player_score))
		if player_score < current_best:
			winner = player
			current_best = player_score

	print(winner.player_name + " wins!!")


func _on_new_current_player(player_id: int) -> void:
	#print(end_game_player_id)
	if player_id == end_game_player_id:
		turn_manager.no_ones_turn()
		end_game.emit()


func _on_player_ending_game(player_id: int) -> void:
	end_game_player_id = player_id
	# TODO: Warn players this is their last turn with a pop up
