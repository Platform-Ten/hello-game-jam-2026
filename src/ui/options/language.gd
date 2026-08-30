extends Control

# Ścieżki do Twoich checkboxów
@onready var check_polish: CheckBox = $VBoxContainer/HBoxContainer/CheckBox
@onready var check_english: CheckBox = $VBoxContainer/HBoxContainer2/CheckBox

func _ready() -> void:
	# 1. Zaznaczamy checkbox na podstawie aktualnego języka
	_sync_checkboxes()

	# 2. Podpinamy reakcję na kliknięcie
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
		# Blokada: gracz nie może odznaczyć aktywnego języka na pusty
		check_polish.set_pressed_no_signal(true)

func _on_english_toggled(toggled_on: bool) -> void:
	if toggled_on:
		TranslationServer.set_locale("en")
		check_polish.set_pressed_no_signal(false)
	else:
		# Blokada: gracz nie może odznaczyć aktywnego języka na pusty
		check_english.set_pressed_no_signal(true)
