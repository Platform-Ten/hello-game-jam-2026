extends Control

@onready var tabliczka = get_node("TabliczkaMalpa") # Zmień na TabliczkaBear lub TabliczkaPig w zależności od węzła!
@onready var rasa_label = $VBoxContainer/Rasa # Szuka wewnątrz tabliczki
@onready var imie_label = $VBoxContainer/Imie

func _ready() -> void:
	# Automatycznie dopasowujemy ścieżkę do tabliczki w zależności od jej nazwy w drzewie
	for child in get_children():
		if child.name.begins_with("Tabliczka"):
			tabliczka = child
			break
			
	if tabliczka:
		tabliczka.visible = false
		# Znajdujemy etykiety wewnątrz tej konkretnej tabliczki
		rasa_label = tabliczka.get_node("VBoxContainer/Rasa")
		imie_label = tabliczka.get_node("VBoxContainer/Imie")

func pokaz_postac() -> void:
	if tabliczka:
		# Tutaj wpisz odpowiednie dane dla danej postaci w każdym skrypcie:
		rasa_label.text = "Goryl" 
		imie_label.text = "Zbyszek"
		tabliczka.visible = not tabliczka.visible
