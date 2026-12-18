extends Timer

@onready var player : CharacterBody3D = get_parent()

@export var max_stam : float
@export var stam_change : float
var current_stam : float

var timer_started : bool = false

var can_regen : bool = false

func _ready():
	timeout.connect(_on_timer_timeout)
	current_stam = max_stam

func _on_timer_timeout() -> void:
	print("Timer Finished")
	can_regen = true


func stamina(delta : float) -> void:
	if current_stam < 0:
		current_stam = 0
	if current_stam > max_stam:
		current_stam = max_stam
	
	if can_regen && current_stam < max_stam:
		current_stam += stam_change * delta
	
	if current_stam <= 0 && !timer_started || !timer_started && player.velocity.length() < 0.1:
		start()
		timer_started = true


func stam_check(state : int , delta : float) -> bool:
	if current_stam > 0:
		match state:
			1:
				current_stam -= stam_change * delta
				return true
			2:
				current_stam -= (stam_change / 4) * delta
				return true
			3:
				current_stam -= (stam_change * 2) * delta
				return true
			_:
				return false
	else:
		return false
