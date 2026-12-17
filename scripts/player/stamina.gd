extends Timer

@onready var player = $".."

@export var max_stam : float
@export var stam_change : float
var current_stam : float

func _ready():
	timeout.connect(_on_timer_timeout)
	current_stam = max_stam

func _on_timer_timeout() -> void:
	print("Timer Finished")
