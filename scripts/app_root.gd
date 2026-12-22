extends Control

const UI = preload("res://scripts/ui/ui_factory.gd")
const HomeScreen = preload("res://scripts/screens/home_screen.gd")
const SessionScreen = preload("res://scripts/screens/session_screen.gd")
const QuestsScreen = preload("res://scripts/screens/quests_screen.gd")
const RecordsScreen = preload("res://scripts/screens/records_screen.gd")
const CollectionScreen = preload("res://scripts/screens/collection_screen.gd")
const ProfileScreen = preload("res://scripts/screens/profile_screen.gd")
const QuizScreen = preload("res://scripts/screens/quiz_screen.gd")

const NAVIGATION := [
	{"page": "Home", "label": "HOME", "icon": "res://assets/ui/nav_home.svg", "left": 0.015, "top": 0.185, "right": 0.105, "bottom": 0.355},
	{"page": "Quests", "label": "QUESTS", "icon": "res://assets/ui/nav_quests.svg", "left": 0.895, "top": 0.185, "right": 0.985, "bottom": 0.355},
	{"page": "Records", "label": "RECORDS", "icon": "res://assets/ui/nav_records.svg", "left": 0.015, "top": 0.665, "right": 0.105, "bottom": 0.835},
	{"page": "Collection", "label": "ITEMS", "icon": "res://assets/ui/nav_collection.svg", "left": 0.895, "top": 0.665, "right": 0.985, "bottom": 0.835},
	{"page": "Profile", "label": "PROFILE", "icon": "res://assets/ui/nav_profile.svg", "left": 0.895, "top": 0.015, "right": 0.985, "bottom": 0.165}
]

var _screen_content: VBoxContainer
var _coins_label: Label
var _level_label: Label
var _current_page := "Home"
var _nav_buttons: Dictionary = {}

func _ready() -> void:
	_build_landscape_shell()
	show_page("Home")

func _build_landscape_shell() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = UI.BG
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)

	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 12
	frame.offset_top = 10
	frame.offset_right = -12
	frame.offset_bottom = -10
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color("#192d25")
	frame_style.border_color = Color("#3d5947")
	frame_style.set_border_width_all(2)
	frame_style.set_corner_radius_all(22)
	frame.add_theme_stylebox_override("panel", frame_style)
	add_child(frame)

	var header := _build_header()
	header.anchor_left = 0.14
	header.anchor_top = 0.025
	header.anchor_right = 0.86
	header.anchor_bottom = 0.15
	add_child(header)

	var content_panel := PanelContainer.new()
	content_panel.anchor_left = 0.125
	content_panel.anchor_top = 0.18
	content_panel.anchor_right = 0.875
	content_panel.anchor_bottom = 0.835
	var content_style := StyleBoxFlat.new()
	content_style.bg_color = Color("#1b3028")
	content_style.border_color = Color("#385342")
	content_style.set_border_width_all(1)
	content_style.set_corner_radius_all(22)
	content_style.content_margin_left = 18
	content_style.content_margin_right = 18
	content_style.content_margin_top = 14
	content_style.content_margin_bottom = 14
	content_panel.add_theme_stylebox_override("panel", content_style)
	add_child(content_panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	content_panel.add_child(scroll)

	_screen_content = VBoxContainer.new()
	_screen_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_screen_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_screen_content.add_theme_constant_override("separation", 12)
	scroll.add_child(_screen_content)

	for item in NAVIGATION:
		_add_corner_navigation(item)

func _build_header() -> Control:
	var panel := UI.card(Color("#223a30"))
	panel.custom_minimum_size = Vector2(0, 64)
	var row := HBoxContainer.new()
	UI.configure_row(row, 12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(row)

	var emblem := TextureRect.new()
	emblem.texture = load("res://assets/ui/nav_home.svg")
	emblem.custom_minimum_size = Vector2(30, 30)
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(emblem)

	var title_column := VBoxContainer.new()
	title_column.add_theme_constant_override("separation", 0)
	row.add_child(title_column)
	title_column.add_child(UI.label("STILLHOLLOW", 18, UI.INK, true))
	title_column.add_child(UI.caption("A LITTLE PROGRESS, EVERY DAY"))
	UI.add_spacer(row)

	var status := VBoxContainer.new()
	status.alignment = BoxContainer.ALIGNMENT_CENTER
	status.add_theme_constant_override("separation", 2)
	row.add_child(status)
	_level_label = UI.label("LEVEL 1", 11, UI.MINT, true)
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.add_child(_level_label)
	_coins_label = UI.label("25  ◈", 15, UI.GOLD, true)
	_coins_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.add_child(_coins_label)
	return panel

func _add_corner_navigation(item: Dictionary) -> void:
	var page := str(item["page"])
	var button := Button.new()
	button.name = "Navigation_" + page
	button.anchor_left = float(item["left"])
	button.anchor_top = float(item["top"])
	button.anchor_right = float(item["right"])
	button.anchor_bottom = float(item["bottom"])
	button.offset_left = 0
	button.offset_top = 0
	button.offset_right = 0
	button.offset_bottom = 0
	button.focus_mode = Control.FOCUS_NONE
	button.tooltip_text = page
	button.add_theme_stylebox_override("normal", _nav_style(false))
	button.add_theme_stylebox_override("hover", _nav_style(true))
	button.add_theme_stylebox_override("pressed", _nav_style(true))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.pressed.connect(_on_navigation_pressed.bind(page))
	add_child(button)

	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 3)
	button.add_child(column)

	var icon := TextureRect.new()
	icon.texture = load(str(item["icon"]))
	icon.custom_minimum_size = Vector2(31, 31)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(icon)

	var label := UI.label(str(item["label"]), 9, UI.MUTED, true)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(label)
	_nav_buttons[page] = button

func _nav_style(highlighted: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#304a3b") if highlighted else Color("#20372d")
	style.border_color = Color("#b4c98b") if highlighted else Color("#536b50")
	style.set_border_width_all(2)
	style.set_corner_radius_all(15)
	style.content_margin_left = 5
	style.content_margin_right = 5
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	return style

func _on_navigation_pressed(page: String) -> void:
	show_page(page)

func show_page(page: String) -> void:
	_current_page = page
	if _screen_content == null:
		return
	for child in _screen_content.get_children():
		_screen_content.remove_child(child)
		child.queue_free()

	var screen: Control
	match page:
		"Home":
			screen = HomeScreen.new()
		"Session":
			screen = SessionScreen.new()
		"Quests":
			screen = QuestsScreen.new()
		"Quiz":
			screen = QuizScreen.new()
		"Records":
			screen = RecordsScreen.new()
		"Collection":
			screen = CollectionScreen.new()
		"Profile":
			screen = ProfileScreen.new()
		_:
			screen = HomeScreen.new()

	screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_screen_content.add_child(screen)
	_connect_screen(screen)
	_refresh_header()
	_refresh_navigation()

func get_active_screen() -> Control:
	if _screen_content == null or _screen_content.get_child_count() == 0:
		return null
	return _screen_content.get_child(0) as Control

func _connect_screen(screen: Control) -> void:
	if screen.has_signal("start_requested"):
		screen.connect("start_requested", Callable(self, "_on_start_requested"))
	if screen.has_signal("navigate_requested"):
		screen.connect("navigate_requested", Callable(self, "_on_navigation_pressed"))
	if screen.has_signal("finished"):
		screen.connect("finished", Callable(self, "_on_session_finished"))
	if screen.has_signal("quiz_requested"):
		screen.connect("quiz_requested", Callable(self, "_on_quiz_requested"))
	if screen.has_signal("quiz_finished"):
		screen.connect("quiz_finished", Callable(self, "_on_quiz_finished"))

func _on_start_requested() -> void:
	show_page("Session")

func _on_quiz_requested() -> void:
	show_page("Quiz")

func _on_session_finished() -> void:
	show_page("Records")

func _on_quiz_finished() -> void:
	show_page("Quests")

func _refresh_header() -> void:
	if is_instance_valid(_coins_label):
		_coins_label.text = "%d  ◈" % SaveStore.get_coins()
	if is_instance_valid(_level_label):
		_level_label.text = "LEVEL %d" % SaveStore.get_level()

func _refresh_navigation() -> void:
	for page in _nav_buttons.keys():
		var button: Button = _nav_buttons[page]
		button.add_theme_stylebox_override("normal", _nav_style(page == _current_page))
		button.add_theme_stylebox_override("hover", _nav_style(true))
		button.add_theme_stylebox_override("pressed", _nav_style(true))
