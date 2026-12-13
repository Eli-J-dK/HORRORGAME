extends CharacterBody3D

@onready var neck := $collision/neck

var gravity : float = 9.8

@export_category("movement variables")

@export var deccel : float

@export var base_speed : float
@export var crouch_speed : float
@export var sprint_speed : float

var prev_state : int = 0

var accelerate : bool = false
var deccelerate : bool = false

func _ready() -> void:
	pass

func _gravity(delta : float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta


func move_state(dir : Vector3) -> int:
	if dir && Input.is_action_pressed("crouch"):
		return 2
	elif dir && Input.is_action_pressed("sprint"):
		return 3
	elif dir:
		return 1
	else:
		return 0

func _movement(dir : Vector3 , state : int , _delta : float) -> void:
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
			velocity.x = dir.x * base_speed
			velocity.z = dir.z * base_speed
		2:
			velocity.x = dir.x * crouch_speed
			velocity.z = dir.z * crouch_speed
		3:
			velocity.x = dir.x * sprint_speed
			velocity.z = dir.z * sprint_speed
		0:
			velocity.x = move_toward(velocity.x , 0 , deccel)
			velocity.z = move_toward(velocity.z , 0 , deccel)
	
	
	
	move_and_slide()


func _physics_process(delta : float) -> void:
	var input_dir := Input.get_vector("move_left" , "move_right" , "move_forward" , "move_backward")
	var dir = (neck.transform.basis * Vector3(input_dir.x , 0.0 , input_dir.y)).normalized()
	
	_gravity(delta)
	var state : int = move_state(dir)
	_movement(dir , state , delta)
