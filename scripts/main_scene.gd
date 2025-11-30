extends Node3D

@export var PlayerScene: PackedScene = preload("res://scenes/player.tscn")

@rpc("any_peer")
func _ready():
	var index = 0
	for i in GameManager.Players:
		var currentPlayer = PlayerScene.instantiate()
		currentPlayer.name = str(GameManager.Players[i].id)
		currentPlayer.set_multiplayer_authority(GameManager.Players[i].id)
		add_child(currentPlayer)
		for spawn in get_tree().get_nodes_in_group("PlayerSpawnPoint"):
			if spawn.name == str(index):
				currentPlayer.global_position = spawn.global_position
				currentPlayer.transform.basis = spawn.transform.basis
				spawn.assign_player(currentPlayer)
				currentPlayer.assign_player_play_area(spawn)
		index += 1
	
	print_debug("Making Camera", multiplayer.is_server())

