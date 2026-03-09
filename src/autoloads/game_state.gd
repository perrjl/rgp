extends Node

const MAX_PEERS = 4
const DEFAULT_PORT := 4343
const DEFAULT_IP := "127.0.0.1"

var peer: ENetMultiplayerPeer
var player_name: String
var player_ids: Array[int]
var num_players = 1
var client_player_index = 0
