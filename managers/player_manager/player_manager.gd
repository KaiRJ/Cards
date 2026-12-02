@icon("res://addons/at-icons/node/head_with_gear.svg")
class_name PlayerManager
extends Node
## Manages the players in a game, including spawning them, managing their
## interactions with the game deck, and dealing their initial hands.

## Emitted when a player selects a card.
signal card_selected(player_id: int, card: Card)

## The game deck that all the players will be connected to.
@export var deck: Deck

## The player on the bottom of the screen.
@export var bottom_player_scene: PackedScene

## The player on the left of the screen.
@export var left_player_scene: PackedScene

## The player on the top of the screen.
@export var top_player_scene: PackedScene

## The player on the right of the screen.
@export var right_player_scene: PackedScene

## All players currently participating in the game.
var players: Array[Player] = []

## The unique ID of the player corresponding to the current client.
var this_player_id: int


## Spawns the players and deals their initial hands.
func spawn_players(players_data: Dictionary[int, String]) -> void:
	add_players_to_scene(players_data)
	deal_initial_hands(players_data.keys())


## Spawns players in the correct positions relative to the current player.
func add_players_to_scene(players_data: Dictionary[int, String]) -> void:
	# get the scenes used for spawning the players
	var n_players: int = len(players_data)
	var player_scenes: Array[PackedScene] = _get_player_scenes(n_players)

	# get the index of the first player to be spawned
	var player_ids: Array[int] = players_data.keys()
	var first_player_idx: int = player_ids.find(this_player_id)

	# loop over all players
	for i: int in range(n_players):
		var player_scene: PackedScene = player_scenes.pop_front()
		var player: Player = player_scene.instantiate()
		players.append(player)
		add_child(player)

		# use % to loop back around the array
		player.player_manager = self
		var player_idx: int = (first_player_idx + i) % n_players
		var player_id: int = player_ids[player_idx]
		var player_name: String = players_data[player_id]
		player.player_id = player_id
		player.player_name = player_name
		player.name_label.text = players_data[player_id]
		player.card_selected.connect(_on_card_selected)
		deck.deal.connect(player._on_dealt_card)


## Deals the initial nine cards to each player for the Golf game mode.
func deal_initial_hands(player_ids: Array[int]) -> void:
	# TODO: Delay until after everything loaded to players see the dealing
	for id: int in player_ids:
		## TODO: Be able to pass deal configuration to function
		for _i: int in range(9):
			var face_down: bool = true
			if _i < 8:
				face_down = false
			deck.deal_card(id, face_down)


## Returns the card at index [param card_idx] in the hand of the player with ID [param player_id].
func get_player_card(player_id: int, card_idx: int) -> Card:
	for player: Player in players:
		if player.player_id == player_id:
			return player.hand.cards[card_idx]
	
	var msg: String = "Player " + str(player_id) + " has no card at index " + str(card_idx)
	push_error(msg)
	return


## Returns the player scenes required for the given number of players.
func _get_player_scenes(n: int) -> Array[PackedScene]:
	if n == 1:
		return [bottom_player_scene]
	elif n == 2:
		return [bottom_player_scene, top_player_scene]
	elif n == 3:
		return [bottom_player_scene, left_player_scene, top_player_scene]
	elif n == 4:
		return [bottom_player_scene, left_player_scene, top_player_scene, right_player_scene]
	else:
		push_error("Unsupport number of players: " + str(n))
		return []


## Forwards a card selection from a player through [signal card_selected].
func _on_card_selected(player_id: int, card_idx: int) -> void:
	card_selected.emit(player_id, card_idx)
