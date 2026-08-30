extends PanelContainer

signal card_clicked(character_data: CharacterData)

@onready var icon_rect: TextureRect = $VBoxContainer/IconRect
@onready var portrait_rect: TextureRect = $VBoxContainer/IconRect/PortraitRect
@onready var name_label: Label = $VBoxContainer/NameLabel
@onready var hp_indicator: TextureRect = $VBoxContainer/IconRect/HPIndicator
@onready var click_button: Button = $ClickButton

var data: CharacterData

func _ready() -> void:
	# Nasłuchujemy kliknięcia w nasz niewidzialny przycisk
	click_button.pressed.connect(_on_button_pressed)

func setup(new_data: CharacterData) -> void:
	data = new_data
	name_label.text = data.display_name
	
	# Nakładanie portretów (Gracz vs Wróg)
	if data.use_empty_card_bg:
		icon_rect.texture = load("res://assets/sprites/cards/EmptyCard.png")
		portrait_rect.texture = data.sprite_texture
		portrait_rect.show()
	else:
		icon_rect.texture = data.sprite_texture
		portrait_rect.hide()
		
	_update_hp_display()

func _update_hp_display() -> void:
	if GameManager.party_hp.has(data):
		var current_hp = GameManager.party_hp[data]
		
		# Ładujemy odpowiednią grafikę w zależności od HP
		match current_hp:
			0:
				hp_indicator.texture = load("res://assets/sprites/effects/Death.png")
				modulate = Color(0.4, 0.4, 0.4, 1.0) # Zgaszona karta
			1:
				hp_indicator.texture = load("res://assets/sprites/effects/HP1.png")
			2:
				hp_indicator.texture = load("res://assets/sprites/effects/HP2.png")
			_:
				# Dla 3 lub więcej HP ładujemy pełną łapę
				hp_indicator.texture = load("res://assets/sprites/effects/HPFull.png")
	else:
		# Awaryjnie dla wrogów (którzy nie mają HP w GameManagerze) 
		# ukrywamy łapę, chyba że wrogowie też mają mieć 1 HP, to możesz to zmienić.
		hp_indicator.hide()

# Funkcja wysyłająca sygnał do CombatScreen
func _on_button_pressed() -> void:
	card_clicked.emit(data)

# Funkcja kontrolowana przez CombatScreen (podświetlanie i blokowanie)
func update_visual_state(is_selected: bool, is_blocked: bool) -> void:
	if is_selected:
		modulate = Color(0.5, 1.0, 0.5, 1.0) # Zielone podświetlenie wybranych
	elif is_blocked:
		modulate = Color(0.5, 0.5, 0.5, 1.0) # Szare zablokowane
	else:
		# Upewniamy się, że martwa postać pozostanie szara, nawet gdy jest odznaczona
		if GameManager.party_hp.has(data) and GameManager.party_hp[data] <= 0:
			modulate = Color(0.4, 0.4, 0.4, 1.0)
		else:
			modulate = Color(1.0, 1.0, 1.0, 1.0) # Normalny biały kolor
			
	click_button.disabled = is_blocked
