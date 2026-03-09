extends Node

const MAX_PEERS = 4
const DEFAULT_PORT := 4343
const DEFAULT_IP := "127.0.0.1"

var peer: ENetMultiplayerPeer
var player_name: String
var player_ids: Array[int]
var num_players = 1
var client_player_index = 0

# Note: peer is local to this server or client only
func host_game(new_player_name: String) -> bool:
	player_name = "Host"
	peer = ENetMultiplayerPeer.new()
	var err := peer.create_server(DEFAULT_PORT, MAX_PEERS)
	if err != OK:
		# Is another server running?
		print_debug("Can't host, address in use")
		return false
	peer.get_host().compress(ENetConnection.COMPRESS_RANGE_CODER)
	multiplayer.set_multiplayer_peer(peer)
	#multiplayer.set_multiplayer_server(peer)
	player_ids.append(multiplayer.get_unique_id())
	
	
	multiplayer.peer_connected.connect(_player_connected)
	multiplayer.peer_disconnected.connect(_player_disconnected)
	multiplayer.connected_to_server.connect(_connected_ok)
	multiplayer.connection_failed.connect(_connected_fail)
	multiplayer.server_disconnected.connect(_server_disconnected)
	return true

func join_game(ip: String, new_player_name: String) -> void:
	assert(ip.is_valid_ip_address() == true)
	
	player_name = new_player_name
	peer = ENetMultiplayerPeer.new()
	peer.create_client(ip, DEFAULT_PORT)
	peer.get_host().compress(ENetConnection.COMPRESS_RANGE_CODER)
	multiplayer.set_multiplayer_peer(peer)


func start_game() -> void:
	start_client_game.rpc()
	get_tree().change_scene_to_packed(Scenes.level_platform)

@rpc("any_peer")
func start_client_game() -> void:
	get_tree().change_scene_to_packed(Scenes.level_platform)

func _player_connected(id: int) -> void:
	if (multiplayer.is_server()):
		print_debug("Player" + str(id) + "connected")
		player_ids.append(id)
		set_players.rpc(num_players + 1, player_ids)
	else:
		print_debug("Connected to server")
		player_ids.append(id)
	#peer.

func _player_disconnected() -> void:
	print_debug("Error, player disconnected")
	get_tree().quit(-1)

func _connected_ok() -> void:
	print_debug("Connected to server")

func _connected_fail() -> void:
	print_debug("Failed to connect to server")

func _server_disconnected() -> void:
	print_debug("Error, disconnected from server")
	get_tree().quit(-1)

@rpc("call_local")
func set_players(new_player_count: int, new_player_ids: Array[int]) -> void:
	num_players = new_player_count
	player_ids = new_player_ids
