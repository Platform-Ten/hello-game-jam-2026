extends Camera3D

@export var move_speed: float = 6.0
@export var bob_amplitude: float = 0.05
@export var bob_frequency: float = 8.0

@onready var path_follow: PathFollow3D = get_parent() as PathFollow3D

var default_y: float = 0.0
var step_time: float = 0.0

func _ready() -> void:
	default_y = position.y

func _process(delta: float) -> void:
	if not path_follow:
		return
	
	var input_axis = Input.get_axis("ui_down", "ui_up")
	
	if input_axis != 0.0:
		path_follow.progress += input_axis * move_speed * delta
		
		# Head bobbing
		step_time += delta * bob_frequency
		position.y = default_y + sin(step_time) * bob_amplitude
	else:
		# Płynny powrót do stabilnej pozycji na postoju
		position.y = lerpf(position.y, default_y, delta * 10.0)
		step_time = 0.0
