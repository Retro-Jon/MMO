extends Node

var PORT : int = 4242
var IP : String = "127.0.0.1"#"192.168.0.47"
var peer : NetworkedMultiplayerENet = NetworkedMultiplayerENet.new()

func _ready():
	_Create_Client()
	get_tree().network_peer = peer
	pass

func _Create_Client():
	peer = NetworkedMultiplayerENet.new()
	peer.create_client(IP, PORT)
	get_tree().network_peer = peer
	peer.connect("connection_succeeded", self, "_connection_succeeded")
	peer.connect("server_disconnected", self, "_server_disconnected")
	peer.connect("connection_succeeded", get_tree().current_scene, "_connection_succeeded")
	pass

func _connection_succeeded():
	print("connected")
	pass

func _server_disconnected():
	print("disconnected")
	get_tree().current_scene.get_node(get_tree().current_scene.current_map).queue_free()
	peer.disconnect("connection_succeeded", self, "_connection_succeeded")
	peer.disconnect("server_disconnected", self, "_server_disconnected")
	peer.disconnect("connection_succeeded", get_tree().current_scene, "_connection_succeeded")
	_Create_Client()
	pass
