extends Node

export var current_map : String

func _ready():
	Server.peer.connect("connection_succeeded", self, "_connection_succeeded")
	pass

func _connection_succeeded():
	var map = load("res://Maps/" + str(current_map) + ".tscn")
	var map_instance = map.instance()
	add_child(map_instance)
	pass
