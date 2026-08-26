extends CanvasLayer

@export var card_scene: PackedScene # Tu idzie w inspektorze `CharacterCard.tscn` jak coś

@onready var ui_control: Control = $Control
@onready var enemy_label: Label = $Control/VBoxContainer/EnemyLabel
@onready var enemy_icon: TextureRect = $Control/VBoxContainer/EnemyIcon
@onready var party_container: HBoxContainer = $Control/VBoxContainer/PartyContainer
@onready var attack_button: Button = $Control/VBoxContainer/AttackButton

var current_enemy: CharacterData
var selected_for_symbiosis: Array[CharacterData] = []
var spawned_cards: Array[Node] = []

func _ready() -> void:
	# Ukrywamy na starcie
	ui_control.visible = false
	attack_button.pressed.connect(_on_attack_pressed)

# Funkcja wywoływana, gdy kamera uderzy w trigger przeciwnika
func start_combat(enemy: CharacterData) -> void:
	current_enemy = enemy
	enemy_label.text = "Cwel: " + enemy.display_name
	enemy_icon.texture = enemy.sprite_texture
	
	selected_for_symbiosis.clear()
	attack_button.disabled = true
	
	_generate_party_cards()
	ui_control.visible = true

func _generate_party_cards() -> void:
	# Czyszczenie starych kart (jeśli to kolejna walka)
	for child in party_container.get_children():
		child.queue_free()
	spawned_cards.clear()
	
	# Zabezpieczenie na czas testów, jeśli pominąłeś Lobby
	var party = GameManager.active_party
	if party.is_empty():
		printerr("ERROR")
		return

	# Generowanie 3 kart dla postaci z drużyny
	for char_data in party:
		var card = card_scene.instantiate()
		party_container.add_child(card)
		
		card.setup(char_data)
		card.card_clicked.connect(_on_party_member_clicked)
		
		# Ustawiamy domyślny wygląd (niezaznaczona, niezablokowana)
		card.update_visual_state(false, false)
		spawned_cards.append(card)

## Wybieranie symbiozy
func _on_party_member_clicked(char_data: CharacterData) -> void:
	# Zaznaczanie / Odznaczanie (tym razem limit to 2 postacie)
	if selected_for_symbiosis.has(char_data):
		selected_for_symbiosis.erase(char_data)
	elif selected_for_symbiosis.size() < 2:
		selected_for_symbiosis.append(char_data)
		
	_update_cards_visuals()
	
	# Przycisk ataku aktywuje się tylko, gdy wybrano równo 2 postacie!!
	attack_button.disabled = selected_for_symbiosis.size() != 2

func _update_cards_visuals() -> void:
	var is_full = selected_for_symbiosis.size() == 2
	
	for card in spawned_cards:
		var is_selected = selected_for_symbiosis.has(card.data)
		# Blokuj kartę, jeśli wybrano już dwie inne
		var should_block = is_full and not is_selected
		card.update_visual_state(is_selected, should_block)

## Wykonanie ataku
func _on_attack_pressed() -> void:
	print("Atakujemy ", current_enemy.display_name, " z: ", selected_for_symbiosis[0].display_name, " oraz ", selected_for_symbiosis[1].display_name)
	# Ot takie zabezpieczenie
	attack_button.disabled = true
	
	# Chowanie UI
	ui_control.visible = false
	
	# Sprawdzanie w globalu walki
	CombatResolver.resolve_attack(
		selected_for_symbiosis[0],
		selected_for_symbiosis[1],
		current_enemy
	)
	
## Funkcja wywoływana z poziomu, gdy gracz przegra atak i dostanie obrażenia
func reset_for_retry() -> void:
	ui_control.visible = true
	selected_for_symbiosis.clear()
	attack_button.disabled = true
	_update_cards_visuals()
