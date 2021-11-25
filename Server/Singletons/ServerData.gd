extends Node

var weapon_data
var mech_data
onready var PlayerScene = preload("res://Player/Player.tscn")

func _ready():
	var weapon_data_file = File.new()
	weapon_data_file.open("res://Data/WeaponData.json", File.READ)
	var weapon_data_json = JSON.parse(weapon_data_file.get_as_text())
	weapon_data_file.close()
	weapon_data = weapon_data_json.result
	
	var mech_data_file = File.new()
	mech_data_file.open("res://Data/MechData.json", File.READ)
	var mech_data_json = JSON.parse(mech_data_file.get_as_text())
	mech_data_file.close()
	mech_data = mech_data_json.result
	pass
