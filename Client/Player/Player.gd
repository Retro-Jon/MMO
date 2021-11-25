extends KinematicBody

export var mech : String = ""
var mech_data : Dictionary = {}
var can_strafe : bool = true
var is_player : bool = false
var speed : float = 5

func _ready():
	set_process_input(false)
	set_network_master(1)
	if name == str(get_tree().get_network_unique_id()):
		$SpringArm/Camera.current = true
		is_player = true
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		rpc_id(1, "_request_mech_data", int(name))
	else:
		$SpringArm/Camera.queue_free()
	
	set_process_input(true)
	pass

var dir : Vector3 = Vector3(0, 0, 0)
var previous_direction : Vector3 = Vector3(0, 0, 0)
puppet var target_pos : Vector3 = Vector3(0, 0, 0)
puppet var target_rot : Vector3 = Vector3(0, 0, 0)
var new_rotation_speed : Vector3 = Vector3(0, 0, 0)

var aim_limit : int = 0

func _input(event):
	if is_player == true:
		if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			if abs(event.relative.x * Settings.MouseSensitivity) >= Settings.MouseSensitivity:
				new_rotation_speed.y = (-event.relative.x * Settings.MouseSensitivity)
			if abs(event.relative.y * Settings.MouseSensitivity) >= Settings.MouseSensitivity:
				new_rotation_speed.x = (-event.relative.y * Settings.MouseSensitivity)
		
		if event.is_action_pressed("Fire_1"):
			rpc_unreliable_id(1, "_attack", mech_data["weapon1"])
	pass

func _process(_delta):
	if is_player == true:
		if Input.is_action_pressed("forward"):
			dir.z = -1
		elif Input.is_action_pressed("backward"):
			dir.z = 1
		else:
			dir.z = 0
		
		if can_strafe == true:
			if Input.is_action_pressed("left"):
				dir.x = -1
			elif Input.is_action_pressed("right"):
				dir.x = 1
			else:
				dir.x = 0
		
		if dir != previous_direction:
			rset_unreliable_id(1, "new_direction", dir)
			previous_direction = dir
		
		$SpringArm.rotation_degrees = $SpringArm.rotation_degrees.linear_interpolate(Vector3(target_rot.x, 0, 0), 0.5)
		rotation_degrees.y = target_rot.y
		
		if new_rotation_speed != Vector3.ZERO:
			rset_unreliable_id(1, "new_rotation_speed", new_rotation_speed)
			new_rotation_speed = Vector3.ZERO
	
	transform.origin = transform.origin.linear_interpolate(target_pos, 0.05)
	pass

puppet func _set_position(new_pos : Vector3):
	target_pos = new_pos
	pass

puppet func _set_rotation(new_rotation : Vector3):
	rotation_degrees = new_rotation
	pass

puppet func _set_mech_data(data : Dictionary):
	mech_data = data
	var new_HUD = ClientData.HUD.instance()
	add_child(new_HUD)
	new_HUD.get_node("Armor").max_value = mech_data["max_armor"]
	new_HUD.get_node("Energy").max_value = mech_data["max_energy"]
	new_HUD.get_node("Armor").value = new_HUD.get_node("Armor").max_value
	new_HUD.get_node("Energy").value = new_HUD.get_node("Energy").max_value
	
	aim_limit = mech_data["aim_limit"]
	pass

puppet func _update(new_armor, new_energy, new_score):
	get_node("HUD").get_node("Armor").value = new_armor
	get_node("HUD").get_node("Energy").value = new_energy
	get_node("HUD").get_node("Score").text = str(new_score)
	pass
