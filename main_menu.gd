extends Node

@export var join_button: Button
@export var host_button: Button
@export var start_button: Button
@export var total_players_label: Label
@export var waiting_label: Label

func _ready() -> void:
	present_play_menu()

@rpc("call_local")
func _process(delta: float) -> void:
	$TotalPlayers.text = str(GameState.num_players) + "/4 Players"


func present_play_menu() -> void:
	join_button.show()
	join_button.set_disabled(false)
	host_button.show()
	host_button.set_disabled(false)
	start_button.hide()
	start_button.set_disabled(true)
	total_players_label.hide()
	waiting_label.hide()

func goto_waiting_menu() -> void:
	join_button.hide()
	join_button.set_disabled(true)
	host_button.hide()
	host_button.set_disabled(true)
	
	if multiplayer.is_server():
		start_button.show()
		start_button.set_disabled(false)
	else:
		waiting_label.show()
	total_players_label.show()

func _on_host_button_pressed() -> void:
	goto_waiting_menu()
	var result: bool = host_game("Host")
	if (result == false):
		get_tree().quit(-1)


func _on_join_button_pressed() -> void:
	if not GameState.DEFAULT_IP.is_valid_ip_address():
		print_debug("invalid ip address")
		get_tree().exit(-1)
	join_game(GameState.DEFAULT_IP, "Client")
	goto_waiting_menu()


func _on_start_button_pressed() -> void:
	start_game.rpc()

# Note: peer is local to this server or client only
func host_game(new_player_name: String) -> bool:
	GameState.player_name = new_player_name
	GameState.peer = ENetMultiplayerPeer.new()
	var err = GameState.peer.create_server(GameState.DEFAULT_PORT, GameState.MAX_PEERS)
	if err != OK:
		# Is another server running?
		print_debug("Can't host, address in use")
		return false
	GameState.peer.get_host().compress(ENetConnection.COMPRESS_RANGE_CODER)
	multiplayer.set_multiplayer_peer(GameState.peer)
	#multiplayer.set_multiplayer_server(peer)
	GameState.player_ids.append(multiplayer.get_unique_id())
	
	
	multiplayer.peer_connected.connect(_player_connected)
	multiplayer.peer_disconnected.connect(_player_disconnected)
	multiplayer.connected_to_server.connect(_connected_ok)
	multiplayer.connection_failed.connect(_connected_fail)
	multiplayer.server_disconnected.connect(_server_disconnected)
	return true

func join_game(ip: String, new_player_name: String) -> void:
	assert(ip.is_valid_ip_address() == true)
	
	GameState.player_name = new_player_name
	GameState.peer = ENetMultiplayerPeer.new()
	GameState.peer.create_client(ip, GameState.DEFAULT_PORT)
	GameState.peer.get_host().compress(ENetConnection.COMPRESS_RANGE_CODER)
	multiplayer.set_multiplayer_peer(GameState.peer)

@rpc("call_local")
func start_game() -> void:
	get_tree().change_scene_to_packed(Scenes.level_platform)


func _player_connected(id: int) -> void:
	if (multiplayer.is_server()):
		print_debug("Player" + str(id) + "connected")
		GameState.player_ids.append(id)
		set_players.rpc(GameState.num_players + 1, GameState.player_ids)
	else:
		print_debug("Connected to server")
		GameState.player_ids.append(id)
	#peer.

func _player_disconnected(id) -> void:
	print_debug("Error, player disconnected")
	get_tree().quit(-1)

func _connected_ok() -> void:
	print_debug("Connected to server")

func _connected_fail() -> void:
	print_debug("Failed to connect to server")

func _server_disconnected() -> void:
	print_debug("Error, disconnected from server")
	get_tree().quit(-1)

@rpc("authority", "call_local")
func set_players(new_player_count: int, new_player_ids: Array[int]) -> void:
	GameState.num_players = new_player_count
	GameState.player_ids = new_player_ids
