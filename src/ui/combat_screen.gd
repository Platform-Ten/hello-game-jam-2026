extends CanvasLayer

@export var card_scene: PackedScene

@onready var ui_control: Control = $Control
@onready var enemies_container: HBoxContainer = $Control/VBoxContainer/EnemiesContainer
@onready var party_container: HBoxContainer = $Control/VBoxContainer/PartyContainer
@onready var attack_button: Button = $Control/VBoxContainer/AttackButton

var selected_target: CharacterData = null
var selected_for_symbiosis: Array[CharacterData] = []

var party_cards: Array[Node] = []
var enemy_cards: Array[Node] = []

func _ready() -> void:
	ui_control.visible = false
	attack_button.pressed.connect(_on_attack_pressed)
	
func start_combat(active_enemies: Array[CharacterData]) -> void:
	selected_target = null
	selected_for_symbiosis.clear()
	attack_button.disabled = true
	
	_generate_cards(active_enemies)
	ui_control.visible = true
	
func _generate_cards(active_enemies: Array[CharacterData]) -> void:
	# Czyszczenie
	for child in party_container.get_children(): child.queue_free()
	for child in enemies_container.get_children(): child.queue_free()
	party_cards.clear()
	enemy_cards.clear()
	
	# 1. Generowanie Wrogów
	for enemy_data in active_enemies:
		var card = card_scene.instantiate()
		enemies_container.add_child(card)
		card.setup(enemy_data)
		# Wrogowie wysyłają sygnał do osobnej funkcji
		card.card_clicked.connect(_on_enemy_clicked)
		card.update_visual_state(false, false)
		enemy_cards.append(card)
		
	# 2. Generowanie Drużyny
	for char_data in GameManager.active_party:
		var card = card_scene.instantiate()
		party_container.add_child(card)
		card.setup(char_data)
		# Drużyna idzie do starej funkcji
		card.card_clicked.connect(_on_party_member_clicked)
		card.update_visual_state(false, false)
		party_cards.append(card)

## Klikanie kart przeciwnika
func _on_enemy_clicked(enemy_data: CharacterData) -> void:
	# Wybieramy tylko 1 cel (kliknięcie innego zmienia cel)
	selected_target = enemy_data
	
	for card in enemy_cards:
		var is_selected = (card.data == selected_target)
		# Karty wrogów odznaczają się, jeśli wybrano innego, ale nie blokują się trwale
		card.update_visual_state(is_selected, false)
		
	_check_attack_ready()
	
## Klikanie naszych kart
func _on_party_member_clicked(char_data: CharacterData) -> void:
	if selected_for_symbiosis.has(char_data):
		selected_for_symbiosis.erase(char_data)
	elif selected_for_symbiosis.size() < 2:
		selected_for_symbiosis.append(char_data)
		
	var is_full = selected_for_symbiosis.size() == 2
	for card in party_cards:
		var is_selected = selected_for_symbiosis.has(card.data)
		card.update_visual_state(is_selected, is_full and not is_selected)
		
	_check_attack_ready()
	
func _check_attack_ready() -> void:
	# Atak aktywny TYLKO gdy wybrano cel ORAZ 2 postacie do symbiozy
	attack_button.disabled = (selected_target == null) or (selected_for_symbiosis.size() != 2)
	
func _on_attack_pressed() -> void:
	attack_button.disabled = true
	ui_control.visible = false
	
	CombatResolver.resolve_attack(
		selected_for_symbiosis[0],
		selected_for_symbiosis[1],
		selected_target # Zmienione: wysyłamy wybranego wroga z UI
	)
	
func reset_for_retry(remaining_enemies: Array[CharacterData]) -> void:
	ui_control.visible = true
	start_combat(remaining_enemies)
