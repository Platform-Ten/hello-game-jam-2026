class_name CameraRails
extends Node3D
## tutorial:	https://www.youtube.com/watch?v=N1lXsRgmVrg

signal reach_checkpoint(checkpoint_id: String)

@export_group("Movement speed")
## Podstawowa prędkość poruszania się "po szynach" (jednostki/sekundę)
@export var base_speed: float = 3.0
## Płynność przyspieszania i hamowania
@export var acceleration: float = 4.0

@export_group("Head bobbing & tilt values")
@export var enable_bobbing: bool = true
@export var bob_frequency: float = 2.5
@export var bob_amplitude: float = 0.06
@export var max_roll_tilt: float = 0.04

@onready var path_follow: PathFollow3D = get_parent() as PathFollow3D
@onready var camera: Camera3D = $Camera3D

var current_speed: float = 0.0
var target_speed: float = 0.0
var bob_timer: float = 0.0
var initial_camera_y: float = 0.0

func _ready() -> void:
	if camera:
		initial_camera_y = camera.position.y

func _process(delta: float) -> void:
	if not path_follow:
		return
		
	# --- KOD DO TESTOWANIA RUCHU KLAWIATURĄ ---
	var is_pressing_forward = Input.is_action_pressed("ui_up") # Strzałka w górę lub 'W'
	set_moving(is_pressing_forward)
	# -----------------------------------------------
		
	_update_movement(delta)
	_apply_juice_effects(delta)

func set_moving(is_moving: bool) -> void:
	target_speed = base_speed if is_moving else 0.0

func _update_movement(delta: float) -> void:
	# Płynne interpolowanie obecnej prędkości do docelowej
	current_speed = lerpf(current_speed, target_speed, acceleration * delta)
	
	# Przesuwanie "wózka" po trasie Path3D
	path_follow.progress += current_speed * delta

func _apply_juice_effects(delta: float) -> void:
	if not camera:
		return
		
	# Bujanie głowy podczas "ruchu"
	if enable_bobbing and current_speed > 0.2:
		bob_timer += delta * current_speed * bob_frequency
		var y_offset = sin(bob_timer) * bob_amplitude
		camera.position.y = initial_camera_y + y_offset
	else:
		# Postój
		camera.position.y = lerpf(camera.position.y, initial_camera_y, delta * 6.0)
		bob_timer = 0.0

	# To się włączy jak już będziemy mieć jakieś "zakręty".
	# Daje to taki fajniejszy przechył. W teorii
	#var turn_rate = path_follow.rotation.y
	#var target_roll = clampf(-turn_rate * 0.05, -max_roll_tilt, max_roll_tilt)
	#camera.rotation.z = lerpf(camera.rotation.z, target_roll, delta * 3.0)
