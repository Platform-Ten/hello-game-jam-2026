extends Control

# Główne menu opcji oraz przycisk powrotu (np. przycisk "X")
@export var main_menu: VBoxContainer       # Przeciągnij węzeł: GlowneMenu
@export var back_button: Button            # Przeciągnij przycisk "X"

# Panele z poszczególnymi ustawieniami (podmenu)
@export var panel_graphic: Control         # Przeciągnij węzeł: Graphic (ten z suwakami/rozdzielczością)
@export var panel_audio: Control           # Przeciągnij węzeł: Audio
@export var panel_controls: Control        # Przeciągnij węzeł: Controls (jeśli posiadasz)
@export var panel_credits: Control         # Przeciągnij węzeł: Credits (jeśli posiadasz)
@export var panel_language: Control        # Przeciągnij węzeł: Language

# Przyciski wewnątrz GlowneMenu
@export var btn_graphic: Button            # GlowneMenu -> Graphic
@export var btn_audio: Button              # GlowneMenu -> Audio
@export var btn_controls: Button           # GlowneMenu -> Controls
@export var btn_credits: Button            # GlowneMenu -> Credits
@export var btn_language: Button           # GlowneMenu -> Language

var nav_stack: Array[Control] = []
var current_panel: Control

func _ready() -> void:
	# 1. Ukrywamy wszystkie podmenu na start i pokazujemy tylko GlowneMenu
	_hide_all_subpanels()
	current_panel = main_menu
	_show_panel(main_menu)

	# 2. Podpinamy przycisk powrotu / zamknięcia
	if back_button:
		back_button.pressed.connect(_on_back_pressed)

	# 3. Podpinamy nawigację do poszczególnych zakładek
	if btn_graphic and panel_graphic:
		btn_graphic.pressed.connect(_navigate_to.bind(panel_graphic))
	if btn_audio and panel_audio:
		btn_audio.pressed.connect(_navigate_to.bind(panel_audio))
	if btn_controls and panel_controls:
		btn_controls.pressed.connect(_navigate_to.bind(panel_controls))
	if btn_credits and panel_credits:
		btn_credits.pressed.connect(_navigate_to.bind(panel_credits))
	if btn_language and panel_language:
		btn_language.pressed.connect(_navigate_to.bind(panel_language))

func _hide_all_subpanels() -> void:
	if panel_graphic: panel_graphic.visible = false
	if panel_audio: panel_audio.visible = false
	if panel_controls: panel_controls.visible = false
	if panel_credits: panel_credits.visible = false
	if panel_language: panel_language.visible = false

func _show_panel(panel: Control) -> void:
	if panel:
		panel.visible = true

func _navigate_to(panel: Control) -> void:
	if current_panel:
		nav_stack.append(current_panel)
		current_panel.visible = false

	current_panel = panel
	_show_panel(current_panel)

func _on_back_pressed() -> void:
	# Jeśli jesteśmy w podmenu (np. Graphic lub Audio) -> wracamy do GlowneMenu
	if not nav_stack.is_empty():
		if current_panel:
			current_panel.visible = false
		current_panel = nav_stack.pop_back()
		_show_panel(current_panel)
	else:
		# Jeśli jesteśmy już w GlowneMenu -> kliknięcie "X" wraca do Menu Głównego gry
		get_tree().change_scene_to_file("res://src/ui/main_menu/menu.tscn")
