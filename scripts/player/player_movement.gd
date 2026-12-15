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

var target_speed : float
@export var base_speed : float
@export var crouch_speed : float
@export var sprint_speed : float

var prev_state : int = 0

func _ready() -> void:
	pass

func _gravity(delta : float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta


func move_state(dir : Vector3 , delta : float) -> int:
	if dir && Input.is_action_pressed("crouch"):
		collision.shape.height = lerpf(collision.shape.height , 1 , 50 * delta)
		
		
		return 2
	elif Input.is_action_pressed("crouch"):
		collision.shape.height = lerpf(collision.shape.height , 1 , 50 * delta)
		
		return 2
	elif dir && Input.is_action_pressed("sprint"):
		collision.shape.height = lerpf(collision.shape.height , 2 , 50 * delta)
		
		return 3
	elif dir:
		collision.shape.height = lerpf(collision.shape.height , 2 , 50 * delta)
		
		return 1
	else:
		collision.shape.height = lerpf(collision.shape.height , 2 , 50 * delta)
		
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
			
			target_speed = base_speed
		2:
			cam.fov = lerp(cam.fov , 80.0 , fov_change * delta)
			
			target_speed = crouch_speed
		3:
			cam.fov = lerp(cam.fov , 85.0 , fov_change * delta)
			
			target_speed = sprint_speed
		0:
			cam.fov = lerp(cam.fov , 75.0 , fov_change * delta)
			
			target_speed = 0
	
	if accelerate:
		velocity.x = move_toward(velocity.x , target_speed * dir.x , accel)
		velocity.z = move_toward(velocity.z , target_speed * dir.z , accel)
	elif deccelerate:
		velocity.x = move_toward(velocity.x , target_speed * dir.x , deccel)
		velocity.z = move_toward(velocity.z , target_speed * dir.z , deccel)
	
	move_and_slide()


func _physics_process(delta : float) -> void:
	var input_dir := Input.get_vector("move_left" , "move_right" , "move_forward" , "move_backward")
	var dir = (neck.transform.basis * Vector3(input_dir.x , 0.0 , input_dir.y)).normalized()
	
	_gravity(delta)
	var state : int = move_state(dir , delta)
	_movement(dir , state , delta)
