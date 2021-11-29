extends Node
class_name Server

var PORT : int = 4242
var peer = NetworkedMultiplayerENet.new()
export var Maps : Array

func _ready():
	var map_index : int = 1
	
	for i in Maps:
		var map = load("res://Maps/" + str(i) + ".tscn")
		var new_map : Node = map.instance()
		new_map.collision_layer = map_index
		
		add_child(new_map)
		map_index += 1
	
	peer.create_server(PORT)
	get_tree().network_peer = peer
	peer.connect("peer_connected", self, "_peer_connected")
	peer.connect("peer_disconnected", self, "_peer_disconnected")
	
	for i in get_children():
		peer.connect("peer_disconnected", i, "_peer_disconnected")
	
	set_network_master(0, true)
	pass

func _peer_connected(id):
	print(id, ": conected")
	pass

func _peer_disconnected(id):
	print(id, ": disconnected")
	_kick(id)
	pass

func _kick(id : int):
	peer.disconnect_peer(id, true)
	pass
