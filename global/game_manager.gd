extends Node
## Globalny skrypt, autoload. Stan gry, wybrane 3 postacie i postęp.
##
## Odpowiada za całą matematykę w tle lub większość,
## do rozwinięcia w komentarzach.

## Customowy sygnał, odpowiada za sprawdzanie najpierw czy postać została dodana do drużyny, czy też zginęła w walce.
signal party_updated(active_party: Array[CharacterData])
signal game_over

## Stała odpowiadająca za rozmiar drużyny.
## Gracze uwielbiają trójki, więc się ich trzymamy.
const MAX_PARTY_SIZE = 3
var active_party: Array[CharacterData] = []
var party_hp: Dictionary = {}
var active_shields: int = 0
var has_focus: bool = false
var poisoned_enemies: Array[CharacterData] = []

func toggle_character(character: CharacterData) -> void:
	if active_party.has(character):
		active_party.erase(character)
		party_hp.erase(character)
	elif active_party.size() < MAX_PARTY_SIZE:
		active_party.append(character)
		party_hp[character] = character.max_hp # Przypisanie max HP z pliku .tres na start
		
	party_updated.emit(active_party)

## System życia drużyny
func take_damage(char_data: CharacterData, amount: int = 1) -> void:
	if party_hp.has(char_data):
		party_hp[char_data] -= amount
		
		# Zabezpieczenie przed ujemnym HP
		if party_hp[char_data] <= 0:
			party_hp[char_data] = 0
			print(char_data.display_name, " został(a) wyeliminowana!")
