extends CharacterBody3D

@onready var neck := $neck
@onready var cam := $neck/camera
@onready var collision := $collision
@onready var sprite := $collision/sprite

var gravity : float = 9.8

@export var fov_change : float


@export var weight : float


var accelerate : bool = false
var deccelerate : bool = false
@export var deccel : float
@export var accel : float

var target_speed : float
@export var base_speed : float
@export var crouch_speed : float
@export var sprint_speed : float

@export var stand_height : float
@export var crouch_height : float

var crouching : bool
var target_height : float

var prev_state : int = 0



func _ready() -> void:
	pass

func _gravity(delta : float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta


func set_height(delta : float) -> void:
	if crouching:
		target_height = crouch_height
	else:
		target_height = stand_height
	
	var shape := collision.shape as CapsuleShape3D
	shape.height = lerpf(shape.height , target_height , 10 * delta)
	sprite.mesh.height = shape.height
	neck.position.y = shape.height - 1.01
	
	collision.position.y = shape.height / 2.0


func move_state(dir : Vector3 , _delta : float) -> int:
	if dir && Input.is_action_pressed("crouch"):
		crouching = true
		
		set_height(_delta)
		return 2
	elif Input.is_action_pressed("crouch"):
		crouching = true
		
		set_height(_delta)
		return 2
	elif dir && Input.is_action_pressed("sprint"):
		crouching = false
		
		set_height(_delta)
		return 3
	elif dir:
		crouching = false
		
		set_height(_delta)
		return 1
	else:
		crouching = false
		
		set_height(_delta)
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
			
			target_speed = base_speed * (1 - weight/100)
		2:
			cam.fov = lerp(cam.fov , 80.0 , fov_change * delta)
			
			target_speed = crouch_speed * (1 - weight/100)
		3:
			cam.fov = lerp(cam.fov , 85.0 , fov_change * delta)
			
			target_speed = sprint_speed * (1 - weight/100)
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
	
	
