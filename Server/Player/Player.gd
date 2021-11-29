extends KinematicBody
class_name Player

var mech : String = "M1"
var speed : float = 5
var previous_direction : Vector3 = Vector3(0, 0, 0)
remote var new_direction : Vector3 = Vector3(0, 0, 0)
onready var previous_position : Vector3 = transform.origin
onready var previous_rotation : Vector3 = rotation_degrees
remote var new_rotation_speed : Vector3 = Vector3(0, 0, 0)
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
		
		if new_rotation_speed.y != 0:
			rotation_degrees.y += new_rotation_speed.y
			new_rotation_speed.y = 0
		
		if (rotation_degrees.y != previous_rotation.y or $Attack.rotation_degrees.x != previous_rotation.x) and (abs(previous_rotation.x - $Attack.rotation_degrees.x) > 0 or abs(previous_rotation.y - rotation_degrees.y) > 1):
			rset_unreliable("target_rot", Vector3($Attack.rotation_degrees.x, rotation_degrees.y, 0))
			previous_rotation.y = rotation_degrees.y
			previous_rotation.x = $Attack.rotation_degrees.x
		
		if transform.origin != previous_position and transform.origin.distance_to(previous_position) > 0.5:
			rset_unreliable("target_pos", transform.origin)
			previous_position = transform.origin
		
		if new_rotation_speed.x != 0:
			$Attack.rotation_degrees.x += new_rotation_speed.x
			
			if $Attack.rotation_degrees.x < -ServerData.mech_data[mech]["aim_limit"]:
				$Attack.rotation_degrees.x = -ServerData.mech_data[mech]["aim_limit"]
			elif $Attack.rotation_degrees.x > ServerData.mech_data[mech]["aim_limit"]:
				$Attack.rotation_degrees.x = ServerData.mech_data[mech]["aim_limit"]
			
			new_rotation_speed.x = 0
		
		if new_direction != previous_direction:
			rset("current_direction", new_direction)
			previous_direction = new_direction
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
						map_node._update_scores(target.name)
		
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
