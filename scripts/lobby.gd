extends Node3D

@export var Address = "127.0.0.1"
#@export var Address = "192.168.1.177" # IP4 Address
#@export var Address = "192.168.1.153" # IP4 Address
@export var port = 8910
var peer 
var uni_id:int
var main_scene = "res://scenes/main_scene.tscn"

func _ready():
	multiplayer.peer_connected.connect(peer_connected)
	multiplayer.peer_disconnected.connect(peer_disconnected)
	multiplayer.connected_to_server.connect(connected_to_server)
	multiplayer.connection_failed.connect(connection_failed)
	
	uni_id = multiplayer.get_unique_id()
	if "--server" in OS.get_cmdline_args():
		hostGame()
		
	$ServerBrowser.joinLeaveGame.connect(joinLeaveByIP)

# Called on the server and client
func peer_connected(id):
	print_debug("Player Connected " + str(id))
	
# Called on server and client
func peer_disconnected(id):
	print_debug("Player Disconnected " + str(id))
	
# Called only from clients
func connected_to_server():
	print_debug("Connected to Server!")
	SendPlayerInformation.rpc_id(1, $LineEdit.text, uni_id)
	
# Called only from clients
func connection_failed():
	print_debug("Failed to Connect")

@rpc("any_peer")
func SendPlayerInformation(name, id):
	# This adds it to the server
	print_debug("PLAYER JOINING", name, str(id), GameManager.Players)
	if !GameManager.Players.has(id):
		GameManager.Players[id] = {
			"name": name,
			"id":id,
			"score":0
		}
		print_debug("PLAYER JOINED", GameManager.Players)
	# Server sends it to everyone else
	if multiplayer.is_server():
		for i in GameManager.Players:
			SendPlayerInformation.rpc(GameManager.Players[i].name, i)

@rpc("any_peer")
func RemovePlayerInformation(name, id):
	print_debug("PLAYER LEAVING", name, str(id))
	if GameManager.Players.has(id):
		GameManager.Players.erase(id)
		print_debug("PLAYER LEFT", GameManager.Players)
	
	# Server sends it to everyone else
	if multiplayer.is_server():
		for i in GameManager.Players:
			RemovePlayerInformation.rpc(GameManager.Players[i].name, i)

@rpc("any_peer", "call_local")
func StartGame():
	#var scene = load("res://Scenes/game.tscn").instantiate()
	#get_tree().root.add_child(scene)
	get_tree().change_scene_to_file(main_scene)
	

func hostGame():
	peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(port, 2)
	if error != OK:
		print_debug("Cannot Host: ", error)
		return

	peer.get_host().compress(ENetConnection.COMPRESS_RANGE_CODER)
	
	# Set up multiplayer peer, the peer is the host
	multiplayer.set_multiplayer_peer(peer)
	print_debug("Waiting for Players...")

func _on_host_pressed():
	hostGame()
	#SendPlayerInformation($LineEdit/Label.text, multiplayer.get_unique_id())
	$ServerBrowser.setUpBroadcast($LineEdit.text + "s server")

#func _on_join_pressed():
	#joinLeaveByIP(Address, join_bool)
	#print_debug("JOIN PRESSED")

func joinLeaveByIP(ip, join_bool):
	if join_bool:
		peer = ENetMultiplayerPeer.new()
		peer.create_client(ip, port)
		peer.get_host().compress(ENetConnection.COMPRESS_RANGE_CODER)
		multiplayer.set_multiplayer_peer(peer)
	else:
		RemovePlayerInformation.rpc_id(1, $LineEdit.text, uni_id)


func _on_start_game_pressed():
	StartGame.rpc()

