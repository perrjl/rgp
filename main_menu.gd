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


func start_game() -> void:
	GameState.start_game()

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
	var result := GameState.host_game("Host")
	if (result == false):
		get_tree().quit(-1)


func _on_join_button_pressed() -> void:
	if not GameState.DEFAULT_IP.is_valid_ip_address():
		print_debug("invalid ip address")
		get_tree().exit(-1)
	GameState.join_game(GameState.DEFAULT_IP, "Client")
	goto_waiting_menu()


func _on_start_button_pressed() -> void:
	start_game()
