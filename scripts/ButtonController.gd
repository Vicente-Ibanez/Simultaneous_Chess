extends Node
var selected_creature = null
var hovered_placeable_spot = null
var base_world 
var creature_value = null

@onready var buttons = [
	$Button1, 
	$Button2, 
	$Button3, 
	$Button4, 
	$Button5, 
	$Button6, 
	$Button7, 
	$Button8, 
	$Button9
]


func assign_creature_buttons(creature_values:Array):
	for i in range(0, buttons.size()):
		buttons[i].creature_value = creature_values[i]
		buttons[i].icon = CreatureTemplates.creature_templates[creature_values[i]]["icon"]
		buttons[i].expand_icon = true

func assign_hovered_placeable_spot(hps):
	hovered_placeable_spot = hps

func try_to_place_creature():
	if creature_value and hovered_placeable_spot:
		summon_creature.rpc(creature_value, hovered_placeable_spot.global_position)
		summon_creature(creature_value, hovered_placeable_spot.global_position)

@rpc("any_peer")
func summon_creature(cv, pos):
	if cv:
		base_world = get_tree().get_first_node_in_group("world")
		var creature = CreatureTemplates.creature_templates[cv]["ingame"].instantiate()
		creature.global_position = pos
		get_tree().root.add_child(creature)

func assign_selected_creature(cv):
	creature_value = cv
