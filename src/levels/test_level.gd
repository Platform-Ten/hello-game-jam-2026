extends Node3D

@onready var camera_rig = $Path3D/PathFollow3D/CameraRig
@onready var combat_screen = $CombatScreen

var active_encounter: Node3D = null

func _ready() -> void:
	_inject_test_party()
	
	# Podpinamy sygnały z innych systemów
	camera_rig.encounter_reached.connect(_on_encounter_reached)
	CombatResolver.attack_resolved.connect(_on_attack_resolved)
	GameManager.game_over.connect(_on_game_over)

func _inject_test_party() -> void:
	if GameManager.active_party.is_empty():
		# Zmień na ścieżki do własnych zasobów .tres, żeby na pewno mieć 3 postacie
		GameManager.active_party.append(load("res://config/char_1.tres"))
		GameManager.active_party.append(load("res://config/char_2.tres"))
		GameManager.active_party.append(load("res://config/char_3.tres"))

func _on_encounter_reached(encounter_node: Node3D) -> void:
	active_encounter = encounter_node
	# Otwieramy interfejs walki przekazując dane wroga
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
	# 1. Chowamy UI
	combat_screen.ui_control.visible = false
	
	# 2. Usuwamy wroga ze świata gry
	if active_encounter:
		active_encounter.queue_free()
		active_encounter = null
		
	# 3. Odblokowujemy kamerę i ruszamy w trasę!
	camera_rig.is_in_encounter = false
	camera_rig.set_moving(true)

func _lose_encounter() -> void:
	# 1. Gracz obrywa
	GameManager.take_damage(1)
	print("OOF! HP: ", GameManager.current_party_hp)
	
	# Tutaj możesz dodać efekty (np. trzęsienie ekranu (Screen Shake), mignięcie na czerwono)
	
	combat_screen.reset_for_retry()

func _on_game_over() -> void:
	print("GAME OVER! Cała drużyna nie żyje.")
	# combat_screen.ui_control.visible = false
	# get_tree().reload_current_scene() # Restart poziomu na potrzeby jamu
