extends Control

# Ścieżki do checkboxów w drzewie sceny
@onready var check_polish: CheckBox = $KartkaPanel/Language/VBoxContainer/HBoxContainer/CheckBox
@onready var check_english: CheckBox = $KartkaPanel/Language/VBoxContainer/HBoxContainer2/CheckBox

func _ready() -> void:
	# 1. Zaznaczamy checkbox zależnie od aktualnego języka gry
	_sync_checkboxes()

	# 2. Podpinamy sygnały przełączania
	if check_polish:
		check_polish.toggled.connect(_on_polish_toggled)
	if check_english:
		check_english.toggled.connect(_on_english_toggled)

func _sync_checkboxes() -> void:
	var current_locale = TranslationServer.get_locale()
	if current_locale.begins_with("pl"):
		check_polish.set_pressed_no_signal(true)
		check_english.set_pressed_no_signal(false)
	else:
		check_polish.set_pressed_no_signal(false)
		check_english.set_pressed_no_signal(true)

func _on_polish_toggled(toggled_on: bool) -> void:
	if toggled_on:
		TranslationServer.set_locale("pl")
		check_english.set_pressed_no_signal(false)
	else:
		# Blokada odznaczenia – przynajmniej jeden język musi być aktywny
		check_polish.set_pressed_no_signal(true)

func _on_english_toggled(toggled_on: bool) -> void:
	if toggled_on:
		TranslationServer.set_locale("en")
		check_polish.set_pressed_no_signal(false)
	else:
		# Blokada odznaczenia – przynajmniej jeden język musi być aktywny
		check_english.set_pressed_no_signal(true)

# Twój przycisk powrotu do Menu Głównego
func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://src/ui/main_menu/menu.tscn")
