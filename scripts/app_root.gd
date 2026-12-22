extends Control

const UI = preload("res://scripts/ui/ui_factory.gd")
const HomeScreen = preload("res://scripts/screens/home_screen.gd")
const SessionScreen = preload("res://scripts/screens/session_screen.gd")
const QuestsScreen = preload("res://scripts/screens/quests_screen.gd")
const RecordsScreen = preload("res://scripts/screens/records_screen.gd")
const CollectionScreen = preload("res://scripts/screens/collection_screen.gd")
const ProfileScreen = preload("res://scripts/screens/profile_screen.gd")
const QuizScreen = preload("res://scripts/screens/quiz_screen.gd")

const NAV_ITEMS := ["Home", "Quests", "Records", "Collection", "Profile"]

var _screen_content: VBoxContainer
var _coins_label: Label
var _level_label: Label
var _current_page := "Home"

func _ready() -> void:
	_build_shell()
	show_page("Home")

func _build_shell() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = UI.BG
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)

	var margins := MarginContainer.new()
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margins.add_theme_constant_override("margin_left", 16)
	margins.add_theme_constant_override("margin_right", 16)
	margins.add_theme_constant_override("margin_top", 18)
	margins.add_theme_constant_override("margin_bottom", 12)
	add_child(margins)

	var shell := VBoxContainer.new()
	UI.configure_column(shell, 12)
	margins.add_child(shell)
	shell.add_child(_build_header())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	shell.add_child(scroll)

	_screen_content = VBoxContainer.new()
	_screen_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_screen_content.add_theme_constant_override("separation", 14)
	scroll.add_child(_screen_content)
	shell.add_child(_build_navigation())

func _build_header() -> Control:
	var panel := UI.card(Color("#1d312a"))
	panel.custom_minimum_size = Vector2(0, 68)
	var row := HBoxContainer.new()
	UI.configure_row(row, 10)
	panel.add_child(row)

	var emblem := UI.label("✦", 23, UI.GOLD, true)
	emblem.custom_minimum_size = Vector2(30, 0)
	emblem.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(emblem)
	var title_column := VBoxContainer.new()
	title_column.add_theme_constant_override("separation", 0)
	row.add_child(title_column)
	title_column.add_child(UI.label("STILLHOLLOW", 17, UI.INK, true))
	title_column.add_child(UI.caption("A little progress, every day"))
	UI.add_spacer(row)

	var status := VBoxContainer.new()
	status.alignment = BoxContainer.ALIGNMENT_CENTER
	status.add_theme_constant_override("separation", 1)
	row.add_child(status)
	_level_label = UI.label("LEVEL 1", 11, UI.MINT, true)
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.add_child(_level_label)
	_coins_label = UI.label("25  ◈", 14, UI.GOLD, true)
	_coins_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.add_child(_coins_label)
	return panel

func _build_navigation() -> Control:
	var panel := UI.card(Color("#1d312a"))
	panel.custom_minimum_size = Vector2(0, 72)
	var row := HBoxContainer.new()
	UI.configure_row(row, 5)
	panel.add_child(row)
	for item in NAV_ITEMS:
		var button := UI.button(item, item == _current_page)
		button.custom_minimum_size = Vector2(0, 54)
		button.add_theme_font_size_override("font_size", 12)
		button.pressed.connect(_on_navigation_pressed.bind(item))
		row.add_child(button)
	return panel

func _on_navigation_pressed(page: String) -> void:
	show_page(page)

func show_page(page: String) -> void:
	_current_page = page
	if _screen_content == null:
		return
	for child in _screen_content.get_children():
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
	var margins := get_child(1) as MarginContainer
	if margins == null or margins.get_child_count() == 0:
		return
	var shell := margins.get_child(0) as VBoxContainer
	if shell == null or shell.get_child_count() < 3:
		return
	var old_nav := shell.get_child(2)
	shell.remove_child(old_nav)
	old_nav.queue_free()
	shell.add_child(_build_navigation())
