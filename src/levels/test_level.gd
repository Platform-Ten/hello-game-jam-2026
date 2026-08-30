extends Node3D

@export var death_particles_scene: PackedScene

var active_encounter: Node3D = null

@onready var camera_rig = $Path3D/PathFollow3D/CameraRig
@onready var combat_screen = $CombatScreen
@onready var feedback_hud = $HUD

func _ready() -> void:
	_inject_test_party()
	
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
	combat_screen.start_combat(encounter_node.active_enemies)

func _on_attack_resolved(result: Dictionary) -> void:
	# KROK 0: Zapisujemy, kto został zatruty PRZED tym atakiem (oni zginą na końcu)
	var dying_from_poison = GameManager.poisoned_enemies.duplicate()
	GameManager.poisoned_enemies.clear() # Czyścimy pamięć trucizny
	
	# KROK 1: Główny atak gracza
	if result.get("success", false) == true:
		var name_of_attack = result.get("symbiosis_name", "Atak")
		var target = result.get("target_enemy")
		
		if result.get("is_critical", false):
			feedback_hud.show_message("SYMBIOZA!\n" + name_of_attack, Color.GOLD, true)
			_apply_symbiosis_effects(result.get("effects", []))
		else:
			feedback_hud.show_message(name_of_attack, Color.WHITE, false)
		
		_kill_silently(target)
	else:
		feedback_hud.show_message("PUDŁO!", Color.RED, false)
		_take_damage_logic(result.get("involved_chars", []))
	
	# KROK 2: Obrażenia z trucizny (Kwas wyżera wroga!)
	for p_enemy in dying_from_poison:
		if active_encounter and active_encounter.active_enemies.has(p_enemy):
			print("EFEKT: Trucizna zabija wroga: ", p_enemy.display_name)
			_kill_silently(p_enemy)
	
	# KROK 3: Sprawdzenie stanu (Czy to koniec walki, czy gramy dalej?)
	_resolve_turn_state()

# Tylko animuje wroga i usuwa go z grupy (nie odświeża UI)
func _kill_silently(enemy: CharacterData) -> void:
	var sprite = active_encounter.get_sprite_for_enemy(enemy)
	if sprite:
		var tween = create_tween()
		tween.tween_property(sprite, "scale", Vector3.ZERO, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	active_encounter.active_enemies.erase(enemy)

# Karze gracza (z uwzględnieniem Tarczy)
func _take_damage_logic(involved_chars: Array) -> void:
	if GameManager.active_shields > 0:
		GameManager.active_shields -= 1
		print("Tarcza pochłonęła obrażenia!")
	else:
		for char_data in involved_chars:
			GameManager.take_damage(char_data, 1)

# Sprawdza co się dzieje po opadnięciu kurzu bitewnego
func _resolve_turn_state() -> void:
	if active_encounter == null: return

	# A: Sprawdzamy czy zginęli wszyscy wrogowie (również ci od trucizny)
	if active_encounter.active_enemies.is_empty():
		_win_encounter()
		return

	# B: Sprawdzamy czy nasza drużyna przeżyła
	var alive_count = 0
	for hp in GameManager.party_hp.values():
		if hp > 0: alive_count += 1

	if alive_count < 2:
		print("GAME OVER! Nie masz wystarczającej liczby postaci.")
		return

	# C: Walka trwa, odświeżamy UI dla kolejnego ataku
	combat_screen.reset_for_retry(active_encounter.active_enemies)

func _apply_symbiosis_effects(effects: Array) -> void:
	for effect in effects:
		match effect:
			CharacterData.SymbiosisEffect.HEAL:
				for char_data in GameManager.active_party:
					if GameManager.party_hp.has(char_data) and GameManager.party_hp[char_data] > 0:
						if GameManager.party_hp[char_data] < char_data.max_hp:
							GameManager.party_hp[char_data] += 1
				print("EFEKT: Uleczono żyjących o 1 HP!")
			
			CharacterData.SymbiosisEffect.SHIELD:
				GameManager.active_shields += 1
				print("EFEKT: Dodano ładunek tarczy!")
				
			CharacterData.SymbiosisEffect.FOCUS:
				GameManager.has_focus = true
				print("EFEKT: Następny atak będzie z buffem +1 (Skupienie)!")
				
			CharacterData.SymbiosisEffect.REVIVE:
				for char_data in GameManager.active_party:
					# Szukamy martwego członka drużyny
					if GameManager.party_hp.has(char_data) and GameManager.party_hp[char_data] <= 0:
						GameManager.party_hp[char_data] = 1
						print("EFEKT: Wskrzeszono postać z 1 HP: ", char_data.display_name)
						break # Wskrzeszamy tylko jednego na raz
			
			CharacterData.SymbiosisEffect.POISON:
				# 1. Szukamy wrogów w grupie, którzy nie są obecnie atakowani
				var current_target = combat_screen.selected_target
				var remaining_enemies = []
				for e in active_encounter.active_enemies:
					if e != current_target:
						remaining_enemies.append(e)
				
				# 2. Jeśli jest kogo zatruć, wybieramy losowego
				if remaining_enemies.size() > 0:
					var unlucky_enemy = remaining_enemies.pick_random()
					
					if not GameManager.poisoned_enemies.has(unlucky_enemy):
						GameManager.poisoned_enemies.append(unlucky_enemy)
						
						# 3. Dodajemy wizualny feedback: Zmiana koloru wroga na toksyczny zielony
						var sprite = active_encounter.get_sprite_for_enemy(unlucky_enemy)
						if sprite:
							sprite.modulate = Color(0.3, 1.0, 0.3, 1.0) # Zazielenienie sprite'a 3D
						print("EFEKT: Zatruto wroga obok!")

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
		# ZATRZYMANIE KODU: Czekamy 0.35 sekundy, aż animacje wrogów się skończą
		await get_tree().create_timer(0.35).timeout 
		active_encounter.queue_free()
		active_encounter = null
		
	camera_rig.is_in_encounter = false
	camera_rig.set_moving(true)

func _lose_encounter(involved_chars: Array) -> void:
	# Sprawdzamy, czy gracz ma ładunek tarczy z poprzedniej symbiozy
	if GameManager.active_shields > 0:
		GameManager.active_shields -= 1
		# Tarcza chroni, pokazujemy cyjanowy tekst na środku
		feedback_hud.show_message("TARCZA AKTYWNA!", Color.CYAN, false)
		print("Tarcza!")
	else:
		# Brak tarczy - zadajemy obrażenia
		for char_data in involved_chars:
			GameManager.take_damage(char_data, 1)
			
	# Sprawdzamy stan drużyny
	var alive_count = 0
	for hp in GameManager.party_hp.values():
		if hp > 0: alive_count += 1
		
	if alive_count < 2:
		print("GAME OVER! Nie masz wystarczającej liczby postaci do tworzenia symbiozy.")
		return
		
	# Odświeżamy UI (żeby karty pokazały ew. utratę HP lub nowe tło)
	combat_screen.reset_for_retry(active_encounter.active_enemies)
