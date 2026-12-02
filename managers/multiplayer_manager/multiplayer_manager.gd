class_name MultiplayerManager
extends Node
## Manages multiplayer connections, including hosting and joining game sessions,
## and notifying the game when players connect.

## Emitted when a player successfully joins the game.
## [param id] is the unique multiplayer peer ID of the player.
signal player_joined(id: int)

## The port used for hosting and connecting to game sessions.
@export var PORT: int = 7777

## The default IP address used when joining a game without specifying an address.
@export var DEFAULT_SERVER_IP: String = "localhost"

## The maximum number of clients that can connect to the host.
## Does not include the host itself.
@export var MAX_CONNECTIONS: int = 3


func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)


## Creates a multiplayer server and registers the host as a player.
## Returns [constant OK] on success or an [enum Error] on failure.
func create_game() -> Error:
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var error: Error = peer.create_server(PORT, MAX_CONNECTIONS)
	if error:
		push_error("Cannot host: " + str(error))
		return error

	multiplayer.multiplayer_peer = peer
	player_joined.emit(multiplayer.get_unique_id())
	return OK


## Connects to an existing multiplayer server and registers the player
## once the connection is established.
## [param address] is the server IP address. Uses [member DEFAULT_SERVER_IP]
## if no address is provided.
## Returns [constant OK] if the connection attempt is initiated successfully,
## or an [enum Error] if it fails.
func join_game(address: String = "") -> Error:
	if address.is_empty():
		address = DEFAULT_SERVER_IP

	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var error: Error = peer.create_client(address, PORT)
	if error:
		push_error("Cannot join: " + str(error))
		return error

	multiplayer.multiplayer_peer = peer
	return OK


## Called on the server and all clients when a new peer connects to the 
## multiplayer session.
func _on_peer_connected(_id: int) -> void:
	pass


## Called on the server and clients when a peer disconnects.
## [param id] is the unique multiplayer peer ID of the disconnected player.
func _on_peer_disconnected(id: int) -> void:
	print("Peer Disconnected: " + str(id))


## Called only from the client once they have successfully connected.
func _on_connected_to_server() -> void:
	player_joined.emit(multiplayer.get_unique_id())


## Called only from the client that fails to connect.
func _on_connection_failed(id: int) -> void:
	print("Connection Failed: " + str(id))
