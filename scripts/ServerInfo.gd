extends HBoxContainer

signal joinLeaveGame(ip, join_bool)

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _on_button_toggled(toggled_on):
	print_debug("BUTTON TOGGLED" + str(toggled_on))
	if toggled_on:
		$JoinLeaveServer.text = "Leave Game"
		print_debug("Emitting Join")
		
	else:
		$JoinLeaveServer.text = "Join Game"
	joinLeaveGame.emit($IP.text, toggled_on)
