extends Node
class_name Map

export var collision_layer : int = 0
var current_spawn_point : int = 0
var Scores : Dictionary = {} #id : score

func _ready():
	for i in get_children():
		if i is StaticBody:
			i.collision_layer = collision_layer
			i.collision_mask = collision_layer
	pass

remote func RequestPlayerSpawn(player_id : int, mech : String):
	Scores.keys().append(player_id)
	for i in $Players.get_children():
		rpc_id(player_id, "PlayerSpawn", int(i.name), i.mech, i.transform.origin)
	
	var new_player = ServerData.PlayerScene.instance()
	new_player.mech = mech
	$Players.add_child(new_player)
	new_player.name = str(player_id)
	new_player.transform.origin = $SpawnPoints.get_child(current_spawn_point).transform.origin
	new_player.collision_layer = collision_layer
	new_player.collision_mask = collision_layer
	new_player.map_node = self
	
	current_spawn_point += 1
	if current_spawn_point > $SpawnPoints.get_child_count() - 1:
		current_spawn_point = 0
	
	rpc("PlayerSpawn", player_id, mech, new_player.transform.origin)
	pass

func _peer_disconnected(id):
	if $Players.has_node(str(id)):
		$Players.get_node(str(id)).queue_free()
		var _s = Scores.erase(id)
	rpc("RemovePlayer", id)
	pass

func _update_scores(target_name : String):
	for P in $Players.get_children():
		Scores[int(P.name)] = P.score
	
	if $Players.has_node(target_name):
		$Players.get_node(target_name).queue_free()
		var _s = Scores.erase(int(target_name))
		var server = get_parent() as Server
	
	rpc("_update_scores", Scores)
	pass
