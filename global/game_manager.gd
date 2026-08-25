extends Node
## Globalny skrypt, autoload. Stan gry, wybrane 3 postacie i postęp.
##
## Odpowiada za całą matematykę w tle lub większość,
## do rozwinięcia w komentarzach.

## Customowy sygnał, odpowiada za sprawdzanie najpierw czy postać została dodana do drużyny, czy też zginęła w walce.
signal party_updated(active_party: Array[CharacterData])

## Stała odpowiadająca za rozmiar drużyny.
## Gracze uwielbiają trójki, więc się ich trzymamy.
const MAX_PARTY_SIZE = 3
var active_party: Array[CharacterData] = []

func toggle_character(character: CharacterData) -> void:
	# Jeśli postać jest już w drużynie, usuń ją (odznacz)
	if active_party.has(character):
		active_party.erase(character)
	# W przeciwnym razie, jeśli jest miejsce, dodaj (zaznacz)
	elif active_party.size() < MAX_PARTY_SIZE:
		active_party.append(character)
		
	# Customowy Signal
	party_updated.emit(active_party)

#signal character_hp_changed(character_id: StringName, new_hp: int)
#signal character_died(character_id: StringName)
#
#var active_party: Array[CharacterData] = []
#var party_hp: Dictionary = {}
#
#func add_to_party(character: CharacterData) -> bool:
	#if active_party.size() >= 3 or active_party.has(character):
		#return false
		#
	#active_party.append(character)
	#party_hp[character.id] = character.max_hp
	#party_updated.emit(active_party)
	#return true
#
#func take_damage(character_id: StringName, amount: int) -> void:
	#if party_hp.has(character_id):
		#party_hp[character_id] -= amount
		#character_hp_changed.emit(character_id, party_hp[character_id])
		#
		#if party_hp[character_id] <= 0:
			#character_died.emit(character_id)
