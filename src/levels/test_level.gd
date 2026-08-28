extends Node3D

@export var death_particles_scene: PackedScene

var active_encounter: Node3D = null

@onready var camera_rig = $Path3D/PathFollow3D/CameraRig
@onready var combat_screen = $CombatScreen
@onready var feedback_hud = $HUD

func _ready() -> void:
	_inject_test_party()
	
	# Podpinamy sygnały z innych systemów
	camera_rig.encounter_reached.connect(_on_encounter_reached)
	CombatResolver.attack_resolved.connect(_on_attack_resolved)

func _inject_test_party() -> void:
	if GameManager.active_party.is_empty():
		# Ścieżki do plików .tres
		GameManager.active_party.append(load("res://config/char_1.tres"))
		GameManager.active_party.append(load("res://config/char_2.tres"))
		GameManager.active_party.append(load("res://config/char_3.tres"))

func _on_encounter_reached(encounter_node: Node3D) -> void:
	active_encounter = encounter_node
	# Przekazujemy TERAZ TABLICĘ aktywnych wrogów, a nie pojedynczego
	combat_screen.start_combat(encounter_node.active_enemies)

func _on_attack_resolved(result: Dictionary) -> void:
	if result.get("success", false) == true:
		var name_of_attack = result.get("symbiosis_name", "Atak")
		var target = result.get("target_enemy")
		var is_critical = result.get("is_critical", false)
		if is_critical:
			# Pokazujemy epicki napis i odpalamy efekty z kart!
			_show_feedback_text("SYMBIOZA!\n" + name_of_attack, Color.GOLD)
			_apply_symbiosis_effects(result.get("effects", []))
		else:
			_show_feedback_text(name_of_attack, Color.WHITE)
			
		_kill_individual_enemy(target)
	else:
		_show_feedback_text("PUDŁO!", Color.RED)
		_lose_encounter()

func _apply_symbiosis_effects(effects: Array) -> void:
	for effect in effects:
		match effect:
			CharacterData.SymbiosisEffect.HEAL:
				# Leczymy drużynę do maksimum (lub o 1 HP)
				if GameManager.current_party_hp < GameManager.max_party_hp:
					GameManager.current_party_hp += 1
					print("Uleczono 1 HP! Obecne HP: ", GameManager.current_party_hp)
			
			CharacterData.SymbiosisEffect.SHIELD:
				print("ZDOBYTO TARCZĘ! (Do oprogramowania: ignoruje następne obrażenia)")
				
			CharacterData.SymbiosisEffect.PIERCE:
				print("PRZEBICIE! (Do oprogramowania: zabija dodatkowego wroga w tle)")
			
			CharacterData.SymbiosisEffect.POISON:
				print("TRUCIZNA! (Do oprogramowania: nakłada status na wrogów)")

func _show_feedback_text(msg: String, color: Color) -> void:
	# Delegujemy zadanie do naszej nowej, mądrej sceny UI!
	feedback_hud.show_message(msg, color)

func _kill_individual_enemy(enemy: CharacterData) -> void:
	var sprite = active_encounter.get_sprite_for_enemy(enemy)
	
	if sprite:
		var tween = create_tween()
		tween.tween_property(sprite, "scale", Vector3.ZERO, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		await tween.finished
		
		# Tu idzie `death_particles.tscn` w miejscu sprite.global_position
		
	active_encounter.active_enemies.erase(enemy)
	
	if active_encounter.active_enemies.is_empty():
		_win_encounter()
	else:
		combat_screen.reset_for_retry(active_encounter.active_enemies)

## Ta funkcja odpala się dopiero, gdy padnie KAŻDY CWEL
func _win_encounter() -> void:
	if active_encounter:
		active_encounter.queue_free()
		active_encounter = null
		
	camera_rig.is_in_encounter = false
	camera_rig.set_moving(true)

func _lose_encounter() -> void:
	GameManager.take_damage(1)
	combat_screen.reset_for_retry(active_encounter.active_enemies)
