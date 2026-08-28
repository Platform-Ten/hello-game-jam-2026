extends Control

@onready var tabliczka = $TabliczkaMalpa
@onready var rasa_label = $TabliczkaMalpa/VBoxContainer/RasaMalpa
@onready var imie_label = $TabliczkaMalpa/VBoxContainer/ImieMalpa

func _ready() -> void:
	# Na start schowaj tabliczkę
	if tabliczka:
		tabliczka.visible = false

func pokaz_goryla() -> void:
	if tabliczka:
		rasa_label.text = "Goryl"
		imie_label.text = "Zbyszek"
		tabliczka.visible = not tabliczka.visible
