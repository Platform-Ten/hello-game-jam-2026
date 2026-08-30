extends Node2D

# Karty postaci
@onready var karta_goryl = $KartaGORYL
@onready var karta_bear = $KartaBEAR
@onready var karta_bird = $KartaBIRD
@onready var karta_pig = $KartaPIG
@onready var karta_skunks = $KartaSKUNKS

# Opisy postaci (tabliczki info)
@onready var info_goryl = $MarginContainerGoryl
@onready var info_bear = $MarginContainerBEAR
@onready var info_bird = $MarginContaineBIRD
@onready var info_pig = $MarginContainePIG
@onready var info_skunks = $MarginContaineSKUNKS

func _ready() -> void:
	# Ukrycie kart na starcie
	karta_goryl.visible = false
	karta_bear.visible = false
	karta_bird.visible = false
	karta_pig.visible = false
	karta_skunks.visible = false

	# Ukrycie opisów na starcie
	info_goryl.visible = false
	info_bear.visible = false
	info_bird.visible = false
	info_pig.visible = false
	info_skunks.visible = false

# --- GORYL ---
func _on_goryl_mouse_entered() -> void:
	karta_goryl.visible = true
	info_goryl.visible = true

func _on_goryl_mouse_exited() -> void:
	karta_goryl.visible = false
	info_goryl.visible = false

# --- ŚWINIA (PIG) ---
func _on_pig_mouse_entered() -> void:
	karta_pig.visible = true
	info_pig.visible = true

func _on_pig_mouse_exited() -> void:
	karta_pig.visible = false
	info_pig.visible = false

# --- PTAK (BIRD) ---
func _on_bird_mouse_entered() -> void:
	karta_bird.visible = true
	info_bird.visible = true

func _on_bird_mouse_exited() -> void:
	karta_bird.visible = false
	info_bird.visible = false

# --- SKUNKS ---
func _on_skunks_mouse_entered() -> void:
	karta_skunks.visible = true
	info_skunks.visible = true

func _on_skunks_mouse_exited() -> void:
	karta_skunks.visible = false
	info_skunks.visible = false

# --- NIEDŹWIEDŹ (BEAR) ---
func _on_bear_mouse_entered() -> void:
	karta_bear.visible = true
	info_bear.visible = true

func _on_bear_mouse_exited() -> void:
	karta_bear.visible = false
	info_bear.visible = false
