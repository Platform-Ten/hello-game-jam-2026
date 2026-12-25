extends Node

# Inspektor!!
@export_group("Dane postaci (.tres)")
@export var goryl_data: CharacterData
@export var bear_data: CharacterData
@export var pig_data: CharacterData
@export var bird_data: CharacterData
@export var skunks_data: CharacterData

@export_file("*.tscn") var level_scene_path: String = "res://levels/01_jam_level/jam_level_Enviro.tscn"

# UI
@onready var header_label: Label = $CanvasLayer/ChoosePlayer
@onready var start_button: Button = $CanvasLayer/BottomBar/StartButton
@onready var party_slots: Array[Button] = [
	$CanvasLayer/BottomBar/Slot1,
	$CanvasLayer/BottomBar/Slot2,
	$CanvasLayer/BottomBar/Slot3
]

# Panel podglądu postaci
@onready var preview_panel: Control = $CanvasLayer/PreviewPanel
@onready var name_label: Label = $CanvasLayer/PreviewPanel/VBoxContainer/NameLabel
@onready var card_texture: TextureRect = $CanvasLayer/PreviewPanel/VBoxContainer/CardTexture
@onready var attack_icon_rect: TextureRect = $CanvasLayer/PreviewPanel/VBoxContainer/AttackRow/AttackIcon
@onready var effect_label: Label = $CanvasLayer/PreviewPanel/VBoxContainer/EffectLabel
@onready var desc_label: Label = $CanvasLayer/PreviewPanel/VBoxContainer/DescLabel

# Popup symbolu ataku
@onready var symbol_popup: Control = $CanvasLayer/SymbolPopup
@onready var symbol_title: Label = $CanvasLayer/SymbolPopup/VBoxContainer/SymbolTitle
@onready var beat_icons: Array[TextureRect] = [
	$CanvasLayer/SymbolPopup/VBoxContainer/BeatsRow/BeatIcon1,
	$CanvasLayer/SymbolPopup/VBoxContainer/BeatsRow/BeatIcon2
]
@onready var lose_icons: Array[TextureRect] = [
	$CanvasLayer/SymbolPopup/VBoxContainer/LosesRow/LoseIcon1,
	$CanvasLayer/SymbolPopup/VBoxContainer/LosesRow/LoseIcon2
]

@onready var voice_sfx: AudioStreamPlayer = $MusicPlayer

var roster = {}
var element_icons: Dictionary = {} # CharacterData.Type -> Texture2D
var selected_characters: Array[CharacterData] = []
var previewed_character: CharacterData = null

func _ready() -> void:
	roster = {
		"goryl":  { "btn": $Goryl,  "data": goryl_data },
		"bear":   { "btn": $Bear,   "data": bear_data },
		"pig":    { "btn": $Pig,    "data": pig_data },
		"bird":   { "btn": $Bird,   "data": bird_data },
		"skunks": { "btn": $Skunks, "data": skunks_data }
	}
	
	for key in roster:
		var entry: Dictionary = roster[key]
		var btn: TextureButton = entry["btn"]
		var data: CharacterData = entry["data"]
		
		# Zapamiętujemy oryginalne tekstury, aby wybrane postacie mogły świecić na stałe
		entry["normal_tex"] = btn.texture_normal
		entry["glow_tex"] = btn.texture_hover if btn.texture_hover else btn.texture_normal
		btn.toggle_mode = false
		
		btn.mouse_entered.connect(_on_character_hovered.bind(key))
		btn.pressed.connect(_on_character_clicked.bind(key))
		
		if data != null and data.attack_icon != null:
			element_icons[data.element] = data.attack_icon

	# Kliknięcie w slot usuwa postać, hover pokazuje jej podgląd
	for i in range(party_slots.size()):
		party_slots[i].pressed.connect(_on_party_slot_clicked.bind(i))
		party_slots[i].mouse_entered.connect(_on_party_slot_hovered.bind(i))

	# Hover na ikonie ataku otwiera popup z diagramem
	attack_icon_rect.mouse_entered.connect(_show_symbol_popup)
	attack_icon_rect.mouse_exited.connect(_hide_symbol_popup)
	
	start_button.pressed.connect(_on_start_pressed)
	
	preview_panel.hide()
	symbol_popup.hide()
	_refresh_ui()

## Podgląd postaci
func _on_character_hovered(key: String) -> void:
	var data: CharacterData = roster[key]["data"]
	if data == null:
		push_warning("Brak pliku CharacterData (.tres) dla: " + key)
		return
	_show_character_preview(data)

func _on_party_slot_hovered(slot_index: int) -> void:
	if slot_index < selected_characters.size():
		_show_character_preview(selected_characters[slot_index])

func _show_character_preview(data: CharacterData) -> void:
	previewed_character = data
	preview_panel.show()
	symbol_popup.hide()
	
	name_label.text = tr(data.display_name)
	card_texture.texture = data.card_texture if data.card_texture else data.sprite_texture
	attack_icon_rect.texture = data.attack_icon
	effect_label.text = CombatResolver.get_effect_description(data.symbiosis_effect)
	desc_label.text = tr(data.description)

## Popup symbolu ataku
func _show_symbol_popup() -> void:
	if previewed_character == null:
		return
		
	var elem: CharacterData.Type = previewed_character.element
	symbol_title.text = CombatResolver.get_type_name(elem)
	
	var beats := CombatResolver.get_beats(elem)
	for i in range(beat_icons.size()):
		if i < beats.size() and element_icons.has(beats[i]):
			beat_icons[i].texture = element_icons[beats[i]]
			beat_icons[i].show()
		else:
			beat_icons[i].hide()
			
	var loses := CombatResolver.get_loses_to(elem)
	for i in range(lose_icons.size()):
		if i < loses.size() and element_icons.has(loses[i]):
			lose_icons[i].texture = element_icons[loses[i]]
			lose_icons[i].show()
		else:
			lose_icons[i].hide()
			
	symbol_popup.show()

func _hide_symbol_popup() -> void:
	symbol_popup.hide()

## Klikanie na postacie
func _on_character_clicked(key: String) -> void:
	var data: CharacterData = roster[key]["data"]
	if data == null:
		return
		
	_show_character_preview(data)

	if selected_characters.has(data):
		# Drugie kliknięcie = wyrzucenie z drużyny
		selected_characters.erase(data)
	elif selected_characters.size() < GameManager.MAX_PARTY_SIZE:
		# Pierwsze kliknięcie = dodanie do drużyny + dźwięk zwierzaka
		selected_characters.append(data)
		_play_voice(data)
		_pop_button(roster[key]["btn"])
	
	_refresh_ui()

func _on_party_slot_clicked(slot_index: int) -> void:
	if slot_index < selected_characters.size():
		selected_characters.remove_at(slot_index)
		_refresh_ui()

func _play_voice(data: CharacterData) -> void:
	if voice_sfx and data.voice_sfx:
		voice_sfx.stream = data.voice_sfx
		voice_sfx.play()

func _pop_button(btn: Control) -> void:
	var base_scale := btn.scale
	var tween := create_tween()
	tween.tween_property(btn, "scale", base_scale * 1.1, 0.08)
	tween.tween_property(btn, "scale", base_scale, 0.1)

## Odświeżanie UI
func _refresh_ui() -> void:
	var count := selected_characters.size()
	var is_full := count >= GameManager.MAX_PARTY_SIZE

	header_label.text = "%s (%d/%d)" % [tr("UI_CHOOSE_PLAYER"), count, GameManager.MAX_PARTY_SIZE]

	# 1. Stan wizualny zwierzaków przy ognisku
	for key in roster:
		var entry: Dictionary = roster[key]
		var btn: TextureButton = entry["btn"]
		var data: CharacterData = entry["data"]
		var is_selected := data != null and selected_characters.has(data)
		
		if is_selected:
			btn.texture_normal = entry["glow_tex"]
			btn.modulate = Color(0.65, 1.0, 0.65, 1.0) # Wyraźny, wybrany stan
		elif is_full:
			btn.texture_normal = entry["normal_tex"]
			btn.modulate = Color(0.55, 0.55, 0.55, 1.0) # Przygaszony, gdy drużyna pełna
		else:
			btn.texture_normal = entry["normal_tex"]
			btn.modulate = Color(1.0, 1.0, 1.0, 1.0)

	# 2. Stan 3 slotów na pasku drużyny
	for i in range(party_slots.size()):
		var slot := party_slots[i]
		if i < count:
			var member := selected_characters[i]
			slot.icon = member.head_icon if member.head_icon else member.sprite_texture
			slot.text = "✕"
			slot.tooltip_text = "Kliknij, aby usunąć: " + tr(member.display_name)
			slot.disabled = false
		else:
			slot.icon = null
			slot.text = str(i + 1)
			slot.tooltip_text = ""
			slot.disabled = true

	# 3. Przycisk START (aktywny wyłącznie przy dokładnie 3 postaciach)
	start_button.disabled = (count != GameManager.MAX_PARTY_SIZE)
	if count == GameManager.MAX_PARTY_SIZE:
		start_button.text = "START!"
	else:
		var missing := GameManager.MAX_PARTY_SIZE - count
		start_button.text = "WYBIERZ (%d)" % missing

# --- Start gry ---

func _on_start_pressed() -> void:
	if selected_characters.size() != GameManager.MAX_PARTY_SIZE:
		return

	GameManager.active_party = selected_characters.duplicate()
	GameManager.party_hp.clear()
	for member in GameManager.active_party:
		GameManager.party_hp[member] = member.max_hp

	GameManager.active_shields = 0
	GameManager.has_focus = false
	GameManager.poisoned_enemies.clear()
	GameManager.party_updated.emit(GameManager.active_party)

	get_tree().change_scene_to_file(level_scene_path)
