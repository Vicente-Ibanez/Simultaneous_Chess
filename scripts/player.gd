extends CharacterBody3D

var speed = 9.0
@export var syncPos = Vector3(0,0,0)
var lower_x = -5
var upper_x = 5
var lower_z = -8
var upper_z = 17
var camera


func _ready():
	$MultiplayerSynchronizer.set_multiplayer_authority(str(name).to_int())

func _process(delta):
	if $MultiplayerSynchronizer.get_multiplayer_authority() == multiplayer.get_unique_id():
		pass
	

func _physics_process(delta):
	if $MultiplayerSynchronizer.get_multiplayer_authority() == multiplayer.get_unique_id():
		var input_dir = Input.get_vector("player_left", "player_right", "player_up", "player_back")
		var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		syncPos = global_position
		if direction:
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)
		move_and_slide()
		$Label.text = str(velocity)
		# Clamp player position
		var new_position = position + velocity * delta
		new_position.x = clamp(new_position.x, lower_x, upper_x)
		new_position.z = clamp(new_position.z, lower_z, upper_z)
		global_position = new_position
	else:
		global_position = global_position.lerp(syncPos, .5)
