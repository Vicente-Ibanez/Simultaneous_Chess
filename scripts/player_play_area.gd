extends Marker3D

@onready var camera = $Camera3D
@onready var light = $DirectionalLight3D
var player = null

func _process(delta):
	if player != null:
		pass

func assign_player(p):
	player = p
