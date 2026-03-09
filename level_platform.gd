extends Node

@export var player_nodes: Array[CharacterBody2D]

func _init() -> void:
	# Can access static vars from anywhere, so long as you can reference the class it is from
	print_debug(Global.GRAVITY)

func _ready() -> void:
	#print_debug(get_tree().current_scene.name)
	
	if multiplayer.is_server():
		for i in len(player_nodes):
			#player_nodes[i].hide()
			hide_player_nodes.rpc()
		print_debug("ready serv")
		print_debug(GameState.num_players, " ", len(GameState.player_ids))
		var host_id = multiplayer.get_unique_id()
		#$Player.set_multiplayer_authority(host_id)
		set_player_authority.rpc(0, host_id)
		
		
		#free_unused_players()
		free_unused_players.rpc()
		
		assert(GameState.num_players == len(GameState.player_ids))
		for i in range(1, GameState.num_players):
			#$Player2.set_multiplayer_authority(0)
			var player_id = GameState.player_ids[i]
			print_debug("sync player ", i, " ", player_id)
			player_nodes[i].show()
			set_player_authority.rpc(i, player_id)
	
	#if multiplayer.is_server():
		## For the server, give control of player 2 to the other peer.
		#player2.set_multiplayer_authority(multiplayer.get_peers()[0])
	#else:
		## For the client, give control of player 2 to itself.
		#player2.set_multiplayer_authority(multiplayer.get_unique_id())

@rpc("authority", "call_local")
func set_player_authority(player_node_index: int, id: int) -> void:
	print_debug("Setting player authority for idx: ", player_node_index)
	player_nodes[player_node_index].set_multiplayer_authority(id)
	player_nodes[player_node_index].show()
	GameState.client_player_index = player_node_index

@rpc("authority", "call_local")
func hide_player_nodes() -> void:
	for node in player_nodes:
		node.hide()

func _on_player_update_position(pos: Vector2, vel: Vector2) -> void:
	var idx = GameState.client_player_index
	update_player_position.rpc(pos, vel, idx) # the current client already had its node updated, so update it for everyone else

@rpc("any_peer", "call_remote")
func update_player_position(pos: Vector2, vel: Vector2, idx: int) -> void:
	player_nodes[idx].velocity = vel
	player_nodes[idx].position = pos

@rpc("authority", "call_local")
func free_unused_players() -> void:
	for i in range(0, 4-GameState.num_players):
		var node = player_nodes.pop_back()
		node.queue_free()
