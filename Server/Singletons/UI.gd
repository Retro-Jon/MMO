extends Control

func _ready():
	$Update.connect("timeout", self, "_update")
	$VBoxContainer/Input.connect("text_entered", self, "UserInput")
	pass

func UserInput(input : String):
	$VBoxContainer/Input.text = ""
	ServerLog("> " + input)
	
	var args = input.split(" ")
	
	if args[0] == "list" or args[0] == "ls":
		if args[1] == "users":
			for i in get_tree().multiplayer.get_network_connected_peers():
				ServerLog(str(i) + "\n")
		elif args[1] == "maps":
			for i in get_tree().current_scene.get_children():
				if i != self:
					ServerLog(i.name + "\n")
	elif args[0] == "kick" or args[0] == "k":
		if args[1] == "all":
			for i in get_tree().multiplayer.get_network_connected_peers():
				get_parent()._kick(int(i))
		else:
			get_parent()._kick(int(args[1]))
	pass

func ServerLog(msg : String):
	$VBoxContainer/Output.add_text(msg + "\n")
	pass

func GetIncommingConnectionCount():
	$VBoxContainer/Stats/Incomming_Connections.text = "# Incomming Connections: " + str(get_tree().multiplayer.get_incoming_connections().size())
	pass

func GetUserCount():
	$VBoxContainer/Stats/User_Count.text = "# Connected Users: " + str(get_tree().get_network_connected_peers().size())
	pass

func GetActiveMapCount():
	$VBoxContainer/Stats/Map_Count.text = "# Active Maps: " + str(get_parent().get_child_count() - 1)
	pass

func _update():
	GetIncommingConnectionCount()
	GetUserCount()
	GetActiveMapCount()
	pass
