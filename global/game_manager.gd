extends Node
## Globalny skrypt, autoload. Stan gry, wybrane 3 postacie i postęp.
##
## Odpowiada za całą matematykę w tle lub większość,
## do rozwinięcia w komentarzach.

## Customowy sygnał, odpowiada za sprawdzanie najpierw czy postać została dodana do drużyny, czy też zginęła w walce.
signal party_updated(active_party: Array[CharacterData])
signal party_hp_changed(current_hp: int)
signal game_over

## Stała odpowiadająca za rozmiar drużyny.
## Gracze uwielbiają trójki, więc się ich trzymamy.
const MAX_PARTY_SIZE = 3
var active_party: Array[CharacterData] = []
var max_party_hp: int = 3
var current_party_hp: int = 3

## System życia drużyny
func take_damage(amount: int = 1) -> void:
	current_party_hp -= amount
	party_hp_changed.emit(current_party_hp)
	
	if current_party_hp <= 0:
		game_over.emit()

func toggle_character(character: CharacterData) -> void:
	# Jeśli postać jest już w drużynie, to ją usuwa
	if active_party.has(character):
		active_party.erase(character)
	# W przeciwnym razie, jeśli jest miejsce, ją dodaje
	elif active_party.size() < MAX_PARTY_SIZE:
		active_party.append(character)
		
	party_updated.emit(active_party)
