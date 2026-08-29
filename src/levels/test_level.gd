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
		var char1 = load("res://config/char_1.tres")
		var char2 = load("res://config/char_2.tres")
		var char3 = load("res://config/char_3.tres")
		
		if char1: GameManager.toggle_character(char1)
		if char2: GameManager.toggle_character(char2)
		if char3: GameManager.toggle_character(char3)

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
		var bad_combo = result.get("involved_chars", [])
		_lose_encounter(bad_combo)

func _apply_symbiosis_effects(effects: Array) -> void:
	for effect in effects:
		match effect:
			CharacterData.SymbiosisEffect.HEAL:
				# Przechodzimy przez wszystkie postacie w drużynie
				for char_data in GameManager.active_party:
					# Sprawdzamy, czy postać jest w słowniku HP i czy nadal żyje
					if GameManager.party_hp.has(char_data) and GameManager.party_hp[char_data] > 0:
						# Leczymy tylko tych, którym brakuje HP
						if GameManager.party_hp[char_data] < char_data.max_hp:
							GameManager.party_hp[char_data] += 1
				print("EFEKT SYMBIOZY: Drużyna została uleczona o 1 HP!")
			
			CharacterData.SymbiosisEffect.SHIELD:
				print("EFEKT SYMBIOZY: ZDOBYTO TARCZĘ!")
				
			CharacterData.SymbiosisEffect.PIERCE:
				print("EFEKT SYMBIOZY: PRZEBICIE!")
			
			CharacterData.SymbiosisEffect.POISON:
				print("EFEKT SYMBIOZY: TRUCIZNA!")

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

func _lose_encounter(involved_chars: Array) -> void:
	# 1. Zadajemy po 1 pkt obrażeń nieudacznikom
	for char_data in involved_chars:
		GameManager.take_damage(char_data, 1)
		
	# 2. Sprawdzamy stan drużyny (czy przeżyło co najmniej 2?)
	var alive_count = 0
	for hp in GameManager.party_hp.values():
		if hp > 0: alive_count += 1
		
	if alive_count < 1:
		print("GAME OVER!")
		# Tu później wezwiesz ekran końcowy
		return
		
	combat_screen.reset_for_retry(active_encounter.active_enemies)
