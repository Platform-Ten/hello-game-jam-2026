extends PanelContainer

# Sygnał wysyłany w górę (do Kontrolera), gdy gracz kliknie kartę
signal card_clicked(character_data: CharacterData)

@onready var icon_rect: TextureRect = $VBoxContainer/IconRect
@onready var name_label: Label = $VBoxContainer/NameLabel
@onready var click_button: Button = $ClickButton

var data: CharacterData

# Inicjalizacja wizualna przez Kontroler
func setup(_data: CharacterData) -> void:
	data = _data
	icon_rect.texture = data.sprite_texture
	name_label.text = data.display_name
	
	# Podpinamy sygnał przycisku pod naszą funkcję
	click_button.pressed.connect(_on_button_pressed)

func _on_button_pressed() -> void:
	# Karta nie decyduje czy może dołączyć. Po prostu krzyczy "zostałam kliknięta!"
	card_clicked.emit(data)

# Funkcja wywoływana przez Kontroler, aby zmienić wygląd karty
func update_visual_state(is_selected: bool, is_roster_full: bool) -> void:
	if is_selected:
		# Zaznaczona karta robi się zielonkawa
		modulate = Color(0.5, 1.0, 0.5)
		click_button.disabled = false
	else:
		# Odznaczona wraca do normy
		modulate = Color.WHITE
		# Zablokuj kliknięcie, jeśli gracz ma już 3 postacie, a ta nie jest zaznaczona
		click_button.disabled = is_roster_full
