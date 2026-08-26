extends Node3D

@export var death_particles_scene: PackedScene

var active_encounter: Node3D = null

@onready var camera_rig = $Path3D/PathFollow3D/CameraRig
@onready var combat_screen = $CombatScreen

func _ready() -> void:
	_inject_test_party()
	
	# Podpinamy sygnały z innych systemów
	camera_rig.encounter_reached.connect(_on_encounter_reached)
	CombatResolver.attack_resolved.connect(_on_attack_resolved)
	GameManager.game_over.connect(_on_game_over)

func _inject_test_party() -> void:
	if GameManager.active_party.is_empty():
		# Ścieżki do plików .tres
		GameManager.active_party.append(load("res://config/char_1.tres"))
		GameManager.active_party.append(load("res://config/char_2.tres"))
		GameManager.active_party.append(load("res://config/char_3.tres"))

func _on_encounter_reached(encounter_node: Node3D) -> void:
	active_encounter = encounter_node
	combat_screen.start_combat(encounter_node.enemy_data)

## Rozpatrywanie wyniku walki
func _on_attack_resolved(result: Dictionary) -> void:
	if result["success"] == true:
		print("GIT! Symbioza: ", result["symbioza"])
		_win_encounter()
	else:
		print("OOF!")
		_lose_encounter()

func _win_encounter() -> void:
	
	if active_encounter:
		var tween = create_tween()
		
		# Zmiana skali cwela od 100 do 0 w 0.3 sekundy.
		# Efekt "zapadnięcia się w sobie"
		tween.tween_property(active_encounter, "scale", Vector3.ZERO, 0.3)\
			.set_trans(Tween.TRANS_BACK)\
			.set_ease(Tween.EASE_IN)
		
		if death_particles_scene:
			var boom = death_particles_scene.instantiate()
			add_child(boom)
			boom.global_position = active_encounter.global_position
		
		await tween.finished
		
		active_encounter.queue_free()
		active_encounter = null
		
	# Powrót do zwiedzania
	camera_rig.is_in_encounter = false
	camera_rig.set_moving(true)

func _lose_encounter() -> void:
	# 1. Gracz obrywa
	GameManager.take_damage(1)
	print("OOF! HP: ", GameManager.current_party_hp)
	
	# Tutaj efekty (np. screen shake, miganie)
	
	combat_screen.reset_for_retry()

func _on_game_over() -> void:
	print("GAME OVER!")
	combat_screen.ui_control.visible = false
	get_tree().reload_current_scene()
