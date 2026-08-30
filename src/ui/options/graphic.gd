extends VBoxContainer

@export var resolution_option: OptionButton
@export var fullscreen_check: CheckBox

func _ready() -> void:
	if not resolution_option or not fullscreen_check:
		push_error("Brak przypisanych węzłów w Inspectorze!")
		return

	resolution_option.clear()
	var resolutions = [
		Vector2i(1920, 1080),
		Vector2i(1600, 900),
		Vector2i(1280, 720),
		Vector2i(640, 360),
		Vector2i(320, 180)
	]
	for res in resolutions:
		resolution_option.add_item("%dx%d" % [res.x, res.y])

	load_current_settings()

	resolution_option.item_selected.connect(_on_resolution_selected)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)

func load_current_settings() -> void:
	var mode = DisplayServer.window_get_mode()
	fullscreen_check.button_pressed = (mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)

	var current_size = DisplayServer.window_get_size()
	for i in range(resolution_option.item_count):
		var res_text = resolution_option.get_item_text(i)
		var parts = res_text.split("x")
		if parts.size() == 2 and int(parts[0]) == current_size.x and int(parts[1]) == current_size.y:
			resolution_option.select(i)
			break

func _on_resolution_selected(index: int) -> void:
	# Jeśli jesteśmy w fullscreenie, wyłączamy go, by móc zmienić rozmiar okna
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		fullscreen_check.button_pressed = false

	var text = resolution_option.get_item_text(index)
	var parts = text.split("x")
	if parts.size() == 2:
		var new_size = Vector2i(int(parts[0]), int(parts[1]))
		DisplayServer.window_set_size(new_size)
		center_window(new_size)

func _on_fullscreen_toggled(enabled: bool) -> void:
	if enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		# Po wyjściu z fullscreen przywróć aktualnie wybrany z listy rozmiar
		_on_resolution_selected(resolution_option.selected)

func center_window(new_size: Vector2i) -> void:
	var screen_id = DisplayServer.window_get_current_screen()
	var screen_rect = DisplayServer.screen_get_usable_rect(screen_id)
	var new_pos = screen_rect.position + (screen_rect.size - new_size) / 2
	DisplayServer.window_set_position(new_pos)
