extends Node

export var current_map : String

func _ready():
	var map = load("res://Maps/" + str(current_map) + ".tscn")
	var map_instance = map.instance()
	add_child(map_instance)
	pass
