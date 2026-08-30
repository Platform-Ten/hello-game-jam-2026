extends Node2D

# 1. Dźwięki postaci
@onready var sfx_goryl: AudioStreamPlayer = $GorylSFX
@onready var sfx_bear: AudioStreamPlayer = $BearSFX
@onready var sfx_pig: AudioStreamPlayer = $PigSFX
@onready var sfx_bird: AudioStreamPlayer = $BirdSFX
@onready var sfx_skunks: AudioStreamPlayer = $SkunksSFX

# 2. Karty postaci
@onready var karta_goryl = $KartaGORYL
@onready var karta_bear = $KartaBEAR
@onready var karta_bird = $KartaBIRD
@onready var karta_pig = $KartaPIG
@onready var karta_skunks = $KartaSKUNKS

# 3. Opisy postaci (tabliczki info)
@onready var info_goryl = $backgroundGoryl
@onready var info_bear = $backgroundBEAR
@onready var info_bird = $backgroundBIRD
@onready var info_pig = $backgroundPIG
@onready var info_skunks = $backgroundSKUNKS

func _ready() -> void:
	# Ukrywamy wszystkie karty i opisy na starcie
	_hide_all()

func _hide_all() -> void:
	# Ukrywanie kart
	if karta_goryl: karta_goryl.visible = false
	if karta_bear: karta_bear.visible = false
	if karta_bird: karta_bird.visible = false
	if karta_pig: karta_pig.visible = false
	if karta_skunks: karta_skunks.visible = false

	# Ukrywanie opisów
	if info_goryl: info_goryl.visible = false
	if info_bear: info_bear.visible = false
	if info_bird: info_bird.visible = false
	if info_pig: info_pig.visible = false
	if info_skunks: info_skunks.visible = false

# --- Sygnały kliknięcia poszczególnych zwierzaków ---

func _on_goryl_pressed() -> void:
	if sfx_goryl: sfx_goryl.play()
	_hide_all()
	if karta_goryl: karta_goryl.visible = true
	if info_goryl: info_goryl.visible = true

func _on_bear_pressed() -> void:
	if sfx_bear: sfx_bear.play()
	_hide_all()
	if karta_bear: karta_bear.visible = true
	if info_bear: info_bear.visible = true

func _on_pig_pressed() -> void:
	if sfx_pig: sfx_pig.play()
	_hide_all()
	if karta_pig: karta_pig.visible = true
	if info_pig: info_pig.visible = true

func _on_bird_pressed() -> void:
	if sfx_bird: sfx_bird.play()
	_hide_all()
	if karta_bird: karta_bird.visible = true
	if info_bird: info_bird.visible = true

func _on_skunks_pressed() -> void:
	if sfx_skunks: sfx_skunks.play()
	_hide_all()
	if karta_skunks: karta_skunks.visible = true
	if info_skunks: info_skunks.visible = true
