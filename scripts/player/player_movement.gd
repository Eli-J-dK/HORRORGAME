extends CharacterBody3D

@onready var neck := $neck
@onready var cam := $neck/camera
@onready var collision := $collision
@onready var sprite := $collision/sprite
@onready var stam_timer := $"stamina timer"

var gravity : float = 20

@export_category("Variables")

@export_group("FOV vars")

@export var fov_change : float
@export var fov : float

@export_group("Movement vars")

var prev_state : int = 0

var crouching : bool

var accelerate : bool = false
@export var deccel : float
@export var accel : float

var target_speed : float
@export var base_speed : float
@export var crouch_speed : float
@export var sprint_speed : float

@export_group("Height vars")

var target_height : float
@export var stand_height : float
@export var crouch_height : float

@export_group("Bob vars")

@export var bob_freq : float
@export var bob_amp : float
var bob_time : float



func _ready() -> void:
	pass

func _gravity(delta : float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

func head_bob(delta : float) -> void:
	var target := Vector3(0 , 0.9 , 0)
	
	bob_time += bob_freq * velocity.length() * delta
	
	target.y += sin(bob_time) * bob_amp
	target.x = sin(bob_time * 0.5) * bob_amp
	
	cam.transform.origin = target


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
	if is_on_floor():
		if dir && Input.is_action_pressed("crouch"):
			if stam_timer.stam_check(2 , _delta):
				stam_timer.can_regen = false
				crouching = true
				
				set_height(_delta)
				return 2
			else:
				return 2
		elif Input.is_action_pressed("crouch"):
			crouching = true
				
			set_height(_delta)
			return 4
		elif dir && Input.is_action_pressed("sprint"):
			if stam_timer.stam_check(3 , _delta):
				stam_timer.can_regen = false
				crouching = false
				
				set_height(_delta)
				return 3
			else:
				return 0
		elif dir:
			if stam_timer.stam_check(1 , _delta):
				stam_timer.can_regen = false
				crouching = false
				
				set_height(_delta)
				return 1
			else:
				return 0
		else:
			crouching = false
			
			set_height(_delta)
			return 0
	else:
		return 0


func _movement(dir : Vector3 , state : int , delta : float) -> void:
	
	if prev_state != state:
		if prev_state > state:
			accelerate = false
		elif prev_state < state:
			accelerate = true
		
		prev_state = state
	
	match state:
		1:
			cam.fov = lerp(cam.fov , fov , fov_change * delta)
			target_speed = base_speed
		2:
			cam.fov = lerp(cam.fov , fov , fov_change * delta)
			target_speed = crouch_speed
		4:
			cam.fov = lerp(cam.fov , fov-5 , fov_change * delta)
			target_speed = 0
		3:
			cam.fov = lerp(cam.fov , fov+5 , fov_change * delta)
			target_speed = sprint_speed
		0:
			cam.fov = lerp(cam.fov , fov-5 , fov_change * delta)
			target_speed = 0
	
	if is_on_floor():
		if accelerate:
			velocity.x = move_toward(velocity.x , target_speed * dir.x , accel)
			velocity.z = move_toward(velocity.z , target_speed * dir.z , accel)
		else:
			velocity.x = move_toward(velocity.x , target_speed * dir.x , deccel)
			velocity.z = move_toward(velocity.z , target_speed * dir.z , deccel)
	else:
		if accelerate:
			velocity.x = move_toward(velocity.x , target_speed * dir.x , accel / 7)
			velocity.z = move_toward(velocity.z , target_speed * dir.z , accel / 7)
		else:
			velocity.x = move_toward(velocity.x , target_speed * dir.x , deccel / 7)
			velocity.z = move_toward(velocity.z , target_speed * dir.z , deccel / 7)
	
	if Vector2(velocity.x , velocity.z).length() > 0.1 && is_on_floor():
		head_bob(delta)
	else:
		cam.transform.origin = cam.transform.origin.lerp(Vector3(0 , 0.9 , 0) , 10*delta)
	
	move_and_slide()


func _physics_process(delta : float) -> void:
	var input_dir := Input.get_vector("move_left" , "move_right" , "move_forward" , "move_backward")
	var dir = (neck.transform.basis * Vector3(input_dir.x , 0.0 , input_dir.y)).normalized()
	
	_gravity(delta)
	var state : int = move_state(dir , delta)
	_movement(dir , state , delta)
	stam_timer.stamina(delta)
	
	print(stam_timer.current_stam)
