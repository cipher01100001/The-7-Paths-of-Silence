extends Control
## The title screen: your game's name, Play, Options and Quit. The buttons are
## built in code, so there are no node paths to break. Set the title and the
## scene Play opens in the Inspector, and put your art under the Background node.

## The game's name, shown at the top.
@export var title := "MY GAME"
## The scene the Play button opens.
@export_file("*.tscn") var play_scene := "res://demo/game.tscn"

@onready var options_menu = $OptionsMenu

var _first_button: Button
var _options_button: Button
var _controls_button: Button
var _controls_panel: PanelContainer
var _controls_close_button: Button

const CONTROL_ROWS := [
	["A / D", "Mover izquierda/derecha"],
	["← / →", "Mover izquierda/derecha"],
	["Espacio", "Saltar"],
	["Esc / P", "Pausar"],
	["W / S / ↑ / ↓", "No mueve el personaje"],
]


func _ready() -> void:
	get_tree().paused = false   # in case we came back from a paused game
	_build()
	options_menu.closed.connect(func() -> void: _options_button.grab_focus())
	# Focus Play so Enter, arrow keys and a gamepad work right away.
	_first_button.grab_focus()


func _build() -> void:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 10)
	center.add_child(vbox)

	var label := Label.new()
	label.text = title
	label.theme_type_variation = &"TitleLabel"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(label)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	vbox.add_child(spacer)

	_first_button = _button("Play", func() -> void: Transition.change_scene(play_scene))
	vbox.add_child(_first_button)
	_options_button = _button("Options", func() -> void: options_menu.open())
	vbox.add_child(_options_button)
	_controls_button = _button("Controles", _open_controls)
	vbox.add_child(_controls_button)
	# A desktop game needs Quit; a web build does not.
	if not OS.has_feature("web"):
		vbox.add_child(_button("Quit", Transition.quit))

	_controls_panel = _build_controls_panel()
	add_child(_controls_panel)

	# Keep the options overlay drawn on top of the buttons.
	move_child(options_menu, get_child_count() - 1)


func _button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(180, 0)
	b.pressed.connect(action)
	return b


func _build_controls_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 360)
	panel.set_anchors_and_offsets_preset(
		Control.PRESET_CENTER,
		Control.PRESET_MODE_KEEP_SIZE
	)
	panel.visible = false
	panel.z_index = 10
	panel.mouse_filter = Control.MOUSE_FILTER_STOP

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "Controles"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(480, 260)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	vbox.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	for row in CONTROL_ROWS:
		var key := Label.new()
		key.text = row[0]
		key.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		key.custom_minimum_size.x = 150
		grid.add_child(key)

		var action := Label.new()
		action.text = row[1]
		action.custom_minimum_size.x = 145
		grid.add_child(action)
	scroll.add_child(grid)

	_controls_close_button = Button.new()
	_controls_close_button.text = "Cerrar"
	_controls_close_button.pressed.connect(_close_controls)
	vbox.add_child(_controls_close_button)

	return panel


func _open_controls() -> void:
	_controls_panel.visible = true
	_controls_close_button.grab_focus()


func _close_controls() -> void:
	_controls_panel.visible = false
	_controls_button.grab_focus()
