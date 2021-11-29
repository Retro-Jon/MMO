extends Node

export var collision_layer : int = 0
var current_spawn_point : int = 0
var Scores : Dictionary = {} #id : score

func _ready():
	var _r = $Timer.connect("timeout", self, "timeout")
	pass

remote func PlayerSpawn(player_id : int, mech : String, pos : Vector3):
	if !get_children().has(str(player_id)):
		var new_player : KinematicBody = ClientData.PlayerScene.instance()
		new_player.name = str(player_id)
		new_player.transform.origin = pos
		new_player.mech = mech
		$Players.add_child(new_player)
		
		if player_id == get_tree().get_network_unique_id():
			new_player.get_node("SpringArm/Camera").current = true
	pass

remote func RemovePlayer(id : int):
	if id == get_tree().get_network_unique_id():
		queue_free()
	if $Players.has_node(str(id)):
		$Players.get_node(str(id)).queue_free()

puppet func _update_scores(new_scores : Dictionary):
	Scores = new_scores
	pass

func timeout():
	rpc_id(1, "RequestPlayerSpawn", get_tree().get_network_unique_id(), ClientData.UserMech)
	pass
