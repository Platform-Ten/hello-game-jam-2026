extends PanelContainer

signal card_clicked(character_data: CharacterData)

@onready var icon_rect: TextureRect = $VBoxContainer/IconRect
@onready var name_label: Label = $VBoxContainer/NameLabel
@onready var click_button: Button = $ClickButton
@onready var hp_label = $VBoxContainer/HPLabel

var data: CharacterData

func setup(_data: CharacterData) -> void:
	data = _data
	icon_rect.texture = data.sprite_texture
	name_label.text = data.display_name
	
	_update_hp_display()
	
	# Podpinamy sygnał przycisku pod naszą funkcję
	click_button.pressed.connect(_on_button_pressed)

func _update_hp_display() -> void:
	if GameManager.party_hp.has(data):
		var current_hp = GameManager.party_hp[data]
		hp_label.text = "HP: %d/%d" % [current_hp, data.max_hp]
		
		# Jeśli postać ODEJDZIE, szarzejemy kartę
		if current_hp <= 0:
			modulate = Color(0.4, 0.4, 0.4, 1.0) # Przyciemniona szarość

func _on_button_pressed() -> void:
	# Ziutek nie decyduje czy może "dołączyć"
	card_clicked.emit(data)

## Funkcja wywoływana przez $Global/game_manager.gd
func update_visual_state(is_selected: bool, is_roster_full: bool) -> void:
	if is_selected:
		# Zaznaczona karta
		modulate = Color(0.343, 1.0, 0.765, 1.0)
		click_button.disabled = false
	else:
		modulate = Color.WHITE
		click_button.disabled = is_roster_full
