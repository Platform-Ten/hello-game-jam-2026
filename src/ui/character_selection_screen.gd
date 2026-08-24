extends Control

# Przeciągnij tutaj scenę character_card.tscn w Inspektorze!!
@export var card_scene: PackedScene
@export var available_characters: Array[CharacterData] = [] 

@onready var cards_container: HBoxContainer = $MarginContainer/VBoxContainer/CharContainer
@onready var start_button: Button = $MarginContainer/VBoxContainer/StartButton
@onready var status_label: Label = $MarginContainer/VBoxContainer/StatusLabel

var spawned_cards: Array[Node] = []

func _ready() -> void:
	GameManager.party_updated.connect(_on_party_updated)
	
	_generate_cards()
	
	_update_ui(GameManager.active_party)

func _generate_cards() -> void:
	for char_data in available_characters:
		var card = card_scene.instantiate()
		cards_container.add_child(card)
		
		card.setup(char_data)
		
		card.card_clicked.connect(_on_card_clicked)
		spawned_cards.append(card)

func _on_card_clicked(char_data: CharacterData) -> void:
	GameManager.toggle_character(char_data)

func _on_party_updated(current_party: Array[CharacterData]) -> void:
	_update_ui(current_party)

func _update_ui(current_party: Array[CharacterData]) -> void:
	var is_full = current_party.size() == GameManager.MAX_PARTY_SIZE
	
	for card in spawned_cards:
		# Sprawdzamy czy postać przypisana znajduje się obecnie w drużynie
		var is_selected = current_party.has(card.data)
		card.update_visual_state(is_selected, is_full)
		
	# Aktualizacja tekstów i głównego przycisku
	status_label.text = "Wybrano: %d / %d" % [current_party.size(), GameManager.MAX_PARTY_SIZE]
	start_button.disabled = !is_full
