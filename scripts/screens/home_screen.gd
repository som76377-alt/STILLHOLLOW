extends VBoxContainer

signal start_requested
signal navigate_requested(page: String)

const UI = preload("res://scripts/ui/ui_factory.gd")
const PixelWorld = preload("res://scripts/components/pixel_world.gd")

func _ready() -> void:
	UI.configure_column(self, 12)
	if get_viewport_rect().size.x > get_viewport_rect().size.y:
		_build_landscape_home()
	else:
		_build_compact_home()

func _build_landscape_home() -> void:
	var layout := HBoxContainer.new()
	UI.configure_row(layout, 16)
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(layout)

	var world_column := VBoxContainer.new()
	UI.configure_column(world_column, 8)
	world_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	world_column.size_flags_stretch_ratio = 1.12
	layout.add_child(world_column)
	world_column.add_child(UI.caption("YOUR QUIET CORNER"))
	world_column.add_child(UI.heading("A little progress, every day."))

	var world_card := UI.card(Color("#263e34"))
	world_card.clip_contents = true
	world_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var world := PixelWorld.new()
	world.custom_minimum_size = Vector2(0, 245)
	world.size_flags_vertical = Control.SIZE_EXPAND_FILL
	world_card.add_child(world)
	world_column.add_child(world_card)

	var right_column := VBoxContainer.new()
	UI.configure_column(right_column, 10)
	right_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_column.size_flags_stretch_ratio = 0.88
	layout.add_child(right_column)

	var action_card := UI.card(Color("#263b31"))
	action_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var action_column := VBoxContainer.new()
	UI.configure_column(action_column, 7)
	action_card.add_child(action_column)
	action_column.add_child(UI.label("Ready when you are", 18, UI.INK, true))
	action_column.add_child(UI.caption("Take a focused moment. Your little world grows with your effort."))
	var start_button := UI.button("Start a session   →", true)
	start_button.pressed.connect(func(): start_requested.emit())
	action_column.add_child(start_button)
	right_column.add_child(action_card)

	var stats_row := HBoxContainer.new()
	UI.configure_row(stats_row, 8)
	stats_row.add_child(_stat_card("STUDY TIME", _format_time(SaveStore.get_total_study_seconds()), UI.MINT))
	stats_row.add_child(_stat_card("SESSIONS", str(SaveStore.get_records().size()), UI.GOLD))
	stats_row.add_child(_stat_card("QUIZZES", str(SaveStore.get_quiz_attempts().size()), UI.CLAY))
	right_column.add_child(stats_row)

	var reminder := UI.card()
	reminder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var reminder_column := VBoxContainer.new()
	UI.configure_column(reminder_column, 4)
	reminder.add_child(reminder_column)
	reminder_column.add_child(UI.label("A gentle reminder", 15, UI.INK, true))
	reminder_column.add_child(UI.caption("Small, consistent steps matter more than a perfect day."))
	right_column.add_child(reminder)

func _build_compact_home() -> void:
	add_child(UI.caption("YOUR QUIET CORNER"))
	add_child(UI.heading("A little progress,\nevery day."))
	add_child(UI.caption("Make room for the things you want to learn."))

	var world_card := UI.card(Color("#263e34"))
	world_card.clip_contents = true
	world_card.add_child(PixelWorld.new())
	add_child(world_card)

	var action_card := UI.card(Color("#263b31"))
	var action_column := VBoxContainer.new()
	UI.configure_column(action_column, 9)
	action_card.add_child(action_column)
	action_column.add_child(UI.label("Ready when you are", 18, UI.INK, true))
	action_column.add_child(UI.caption("Take a focused moment. Your little world grows with your effort."))
	var start_button := UI.button("Start a session   →", true)
	start_button.pressed.connect(func(): start_requested.emit())
	action_column.add_child(start_button)
	add_child(action_card)

	var stats_row := HBoxContainer.new()
	UI.configure_row(stats_row, 9)
	stats_row.add_child(_stat_card("STUDY TIME", _format_time(SaveStore.get_total_study_seconds()), UI.MINT))
	stats_row.add_child(_stat_card("SESSIONS", str(SaveStore.get_records().size()), UI.GOLD))
	stats_row.add_child(_stat_card("QUIZZES", str(SaveStore.get_quiz_attempts().size()), UI.CLAY))
	add_child(stats_row)

	var next_card := UI.card()
	var next_column := VBoxContainer.new()
	UI.configure_column(next_column, 5)
	next_card.add_child(next_column)
	next_column.add_child(UI.label("A gentle reminder", 15, UI.INK, true))
	next_column.add_child(UI.caption("Small, consistent steps matter more than a perfect day."))
	add_child(next_card)

func _stat_card(title: String, value: String, accent: Color) -> Control:
	var panel := UI.card(Color("#20352d"))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	panel.add_child(column)
	column.add_child(UI.label(title, 9, UI.MUTED, true))
	var metric := UI.label(value, 17, accent, true)
	metric.add_theme_font_size_override("font_size", 17)
	column.add_child(metric)
	return panel

func _format_time(seconds: int) -> String:
	var hours := int(seconds / 3600)
	var minutes := int((seconds % 3600) / 60)
	if hours > 0:
		return "%dh %02dm" % [hours, minutes]
	return "%dm" % minutes
