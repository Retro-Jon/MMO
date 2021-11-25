extends KinematicBody
class_name Player

var mech : String = "M1"
var speed : float = 5
var new_direction : Vector3 = Vector3(0, 0, 0)
onready var previous_position : Vector3 = transform.origin
onready var previous_rotation : Vector3 = rotation_degrees
var vel : Vector3 = Vector3(0, 0, 0)

var velocity = Vector3.ZERO

var max_armor : int = 0
var max_energy : int = 0
var armor : int = 0
var energy : int = 0
var score : int = 0

var map_node : Map

func _ready():
	$Attack.collision_mask = collision_mask
	max_armor = ServerData.mech_data[mech]["max_armor"]
	max_energy = ServerData.mech_data[mech]["max_energy"]
	armor = max_armor
	energy = max_energy
	pass

func _physics_process(delta):
	if armor > 0:
		var direction = Vector3.ZERO
		direction = new_direction
		
		direction = direction.rotated(Vector3.UP, rotation.y)
		
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		velocity.y -= GamePlay.gravity * delta
		velocity = move_and_slide(velocity, Vector3.UP)
		
		if rotation_degrees != previous_rotation and rotation_degrees.distance_to(previous_rotation) > 1:
			rpc("_set_rotation", rotation_degrees)
			previous_rotation = rotation_degrees
		
		if transform.origin != previous_position and transform.origin.distance_to(previous_position) > 0.5:
			rpc("_set_position", transform.origin)
			previous_position = transform.origin
	pass

remote func _move(new_dir : Vector3):
	new_direction = new_dir
	pass

remote func _turn(new_rotation : float):
	rotation_degrees.y += new_rotation
	pass

remote func _vertical_aim(new_aim_vertical : float):
	$Attack.rotation_degrees.x = new_aim_vertical
	rpc("_update_aim", new_aim_vertical)
	pass

remote func _attack(weapon_name : String):
	if energy > 0:
		energy -= ServerData.weapon_data[weapon_name]["energy_cost"]
		if energy >= ServerData.weapon_data[weapon_name]["energy_cost"] and $Attack.is_colliding():
			var target = $Attack.get_collider() as Player
			if target != null:
				if target:
					target._hit(ServerData.weapon_data[weapon_name]["damage"])
					if target.armor <= 0:
						score += 1
						map_node._update_scores()
					
					_update_player()
	
	if energy < 0:
		energy = 0
	pass

remote func _request_mech_data(id : int):
	rpc_id(id, "_set_mech_data", ServerData.mech_data[mech])
	pass

func _hit(damage : int):
	if armor > 0:
		armor -= damage
		_update_player()
	
	if armor < 0:
		armor = 0
	pass

func _update_player():
	rpc_id(int(name), "_update", armor, energy, score)
	pass
