extends Node

var PORT : int = 4242
var IP : String = "192.168.0.47"#"127.0.0.1"
var peer = NetworkedMultiplayerENet.new()

func _ready():
	peer.create_client(IP, PORT)
	get_tree().network_peer = peer
	peer.connect("connection_succeeded", self, "_connection_succeeded")
	pass

func _connection_succeeded():
	print("connected")
	pass

func FetchSkillDamage(skill_name, requester):
	rpc_id(1, "FetchSkillDamage", skill_name, requester)
	pass

remote func ReturnSkillDamage(s_damage, requester):
	instance_from_id(requester).SetDamage(s_damage)
	pass
