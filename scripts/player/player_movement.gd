extends CharacterBody3D

@onready var neck := $neck
@onready var cam := $neck/camera
@onready var collision := $collision

var gravity : float = 9.8

@export var fov_change : float

@export_category("movement variables")

var accelerate : bool = false
var deccelerate : bool = false

@export var deccel : float
@export var accel : float

@export var base_speed : float
@export var crouch_speed : float
@export var sprint_speed : float

var prev_state : int = 0


func _ready() -> void:
	pass

func _gravity(delta : float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta


func move_state(dir : Vector3) -> int:
	if dir && Input.is_action_pressed("crouch"):
		return 2
	elif Input.is_action_pressed("crouch"):
		return 2
	elif dir && Input.is_action_pressed("sprint"):
		return 3
	elif dir:
		return 1
	else:
		return 0

func _movement(dir : Vector3 , state : int , delta : float) -> void:
	if prev_state != state:
		if prev_state > state:
			deccelerate = true
			accelerate = false
		elif prev_state < state:
			accelerate = true
			deccelerate = false
		prev_state = state
	
	match state:
		1:
			cam.fov = lerp(cam.fov , 80.0 , fov_change * delta)
			
			if accelerate:
				velocity.x = move_toward(velocity.x , base_speed * dir.x , accel)
				velocity.z = move_toward(velocity.z , base_speed * dir.z , accel)
			elif deccelerate:
				velocity.x = move_toward(velocity.x , base_speed * dir.x , deccel)
				velocity.z = move_toward(velocity.z , base_speed * dir.z , deccel)
		2:
			cam.fov = lerp(cam.fov , 80.0 , fov_change * delta)
			
			if accelerate:
				velocity.x = move_toward(velocity.x , crouch_speed * dir.x , accel)
				velocity.z = move_toward(velocity.z , crouch_speed * dir.z , accel)
			elif deccelerate:
				velocity.x = move_toward(velocity.x , crouch_speed * dir.x , deccel)
				velocity.z = move_toward(velocity.z , crouch_speed * dir.z , deccel)
		3:
			cam.fov = lerp(cam.fov , 8.0 , fov_change * delta)
			
			if accelerate:
				velocity.x = move_toward(velocity.x , sprint_speed * dir.x , accel)
				velocity.z = move_toward(velocity.z , sprint_speed * dir.z , accel)
			elif deccelerate:
				velocity.x = move_toward(velocity.x , sprint_speed , deccel)
				velocity.z = move_toward(velocity.z , sprint_speed , deccel)
		0:
			cam.fov = lerp(cam.fov , 75.0 , fov_change * delta)
			
			velocity.x = move_toward(velocity.x , 0 , deccel)
			velocity.z = move_toward(velocity.z , 0 , deccel)
	
	move_and_slide()


func _physics_process(delta : float) -> void:
	var input_dir := Input.get_vector("move_left" , "move_right" , "move_forward" , "move_backward")
	var dir = (neck.transform.basis * Vector3(input_dir.x , 0.0 , input_dir.y)).normalized()
	
	_gravity(delta)
	var state : int = move_state(dir)
	_movement(dir , state , delta)
