extends Node

@export var player_nodes: Array[CharacterBody2D]

func _init() -> void:
	# Can access static vars from anywhere, so long as you can reference the class it is from
	print_debug(Global.GRAVITY)

func _ready() -> void:
	#print_debug(get_tree().current_scene.name)
	for i in len(player_nodes):
		player_nodes[i].disable_mode
		player_nodes[i].hide()
	
	if multiplayer.is_server():
		print_debug(GameState.num_players, " ", len(GameState.player_ids))
		var host_id = multiplayer.get_unique_id()
		player_nodes[0].set_multiplayer_authority(multiplayer.get_unique_id())
		set_player_authority.rpc(0, host_id)
		var peers = multiplayer.get_peers()
		assert(GameState.num_players == len(GameState.player_ids))
		for i in range(1, GameState.num_players):
			#$Player2.set_multiplayer_authority(0)
			var player_id = GameState.player_ids[i]
			player_nodes[i].show()
			set_player_authority.rpc(i, player_id)
	
	#if multiplayer.is_server():
		## For the server, give control of player 2 to the other peer.
		#player2.set_multiplayer_authority(multiplayer.get_peers()[0])
	#else:
		## For the client, give control of player 2 to itself.
		#player2.set_multiplayer_authority(multiplayer.get_unique_id())

@rpc("any_peer")
func set_player_authority(player_node_index: int, id: int) -> void:
	print_debug("Setting player authority for idx: ", player_node_index)
	player_nodes[player_node_index].set_multiplayer_authority(id)
	player_nodes[player_node_index].show()
	GameState.client_player_index = player_node_index


func _on_player_update_position(pos: Vector2, vel: Vector2) -> void:
	var idx = GameState.client_player_index
	update_player_position.rpc(pos, vel, idx) # the current client already had its node updated, so update it for everyone else

@rpc("any_peer", "call_local")
func update_player_position(pos: Vector2, vel: Vector2, idx: int) -> void:
	player_nodes[idx].velocity = vel
	player_nodes[idx].position = pos
