extends Node2D

## Inspektor!!
@export var goryl_data: CharacterData
@export var bear_data: CharacterData
@export var pig_data: CharacterData
@export var bird_data: CharacterData
@export var skunks_data: CharacterData

@onready var start_button: Button = $CanvasLayer/StartButton

var roster = {}
var selected_characters: Array[CharacterData] = []

func _ready() -> void:
	roster = {
		"goryl": {"card": $KartaGORYL, "info": $backgroundGoryl, "sfx": $GorylSFX, "data": goryl_data, "btn": $Goryl},
		"bear": {"card": $KartaBEAR, "info": $backgroundBEAR, "sfx": $BearSFX, "data": bear_data, "btn": $Bear},
		"pig": {"card": $KartaPIG, "info": $backgroundPIG, "sfx": $PigSFX, "data": pig_data, "btn": $Pig},
		"bird": {"card": $KartaBIRD, "info": $backgroundBIRD, "sfx": $BirdSFX, "data": bird_data, "btn": $Bird},
		"skunks": {"card": $KartaSKUNKS, "info": $backgroundSKUNKS, "sfx": $SkunksSFX, "data": skunks_data, "btn": $Skunks}
	}
	_hide_all()
	start_button.pressed.connect(_on_start_pressed)

func _hide_all() -> void:
	for key in roster:
		var data = roster[key]
		if data.card: data.card.hide()
		if data.info: data.info.hide()

func _toggle_selection(key: String) -> void:
	_hide_all()
	var char_info = roster[key]
	var char_data = char_info.data
	
	if char_info.sfx: char_info.sfx.play()
	if char_info.card: char_info.card.show()
	if char_info.info: char_info.info.show()

	if char_data == null: return

	if selected_characters.has(char_data):
		selected_characters.erase(char_data)
		char_info.btn.modulate = Color(1.0, 1.0, 1.0, 1.0) # Zwykły kolor
	else:
		if selected_characters.size() < 3:
			selected_characters.append(char_data)
			char_info.btn.modulate = Color(0.5, 1.0, 0.5, 1.0) # Zielone podświetlenie
	
	start_button.disabled = (selected_characters.size() != 3)

# --- Sygnały Kliknięcia ---
func _on_goryl_pressed() -> void: _toggle_selection("goryl")
func _on_bear_pressed() -> void: _toggle_selection("bear")
func _on_pig_pressed() -> void: _toggle_selection("pig")
func _on_bird_pressed() -> void: _toggle_selection("bird")
func _on_skunks_pressed() -> void: _toggle_selection("skunks")

func _on_start_pressed() -> void:
	GameManager.active_party = selected_characters.duplicate()
	
	GameManager.party_hp.clear()
	for member in GameManager.active_party:
		GameManager.party_hp[member] = member.max_hp
		
	GameManager.active_shields = 0
	GameManager.has_focus = false
	GameManager.poisoned_enemies.clear()

	get_tree().change_scene_to_file("res://src/levels/test_level.tscn")

func _on_goryl_mouse_entered() -> void: pass
func _on_goryl_mouse_exited() -> void: pass
func _on_bear_mouse_entered() -> void: pass
func _on_bear_mouse_exited() -> void: pass
func _on_pig_mouse_entered() -> void: pass
func _on_pig_mouse_exited() -> void: pass
func _on_bird_mouse_entered() -> void: pass
func _on_bird_mouse_exited() -> void: pass
func _on_skunks_mouse_entered() -> void: pass
func _on_skunks_mouse_exited() -> void: pass
