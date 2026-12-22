extends VBoxContainer

const UI = preload("res://scripts/ui/ui_factory.gd")

func _ready() -> void:
	UI.configure_column(self, 13)
	add_child(UI.caption("YOUR JOURNEY"))
	add_child(UI.heading("Records & progress"))
	add_child(UI.caption("A clear record of the time you chose to spend learning."))

	var records: Array = SaveStore.get_records()
	var summary := UI.card(Color("#263e34"))
	var summary_column := VBoxContainer.new()
	UI.configure_column(summary_column, 6)
	summary.add_child(summary_column)
	summary_column.add_child(UI.label("TOTAL FOCUSED TIME", 10, UI.MINT, true))
	summary_column.add_child(UI.label(_format_time(SaveStore.get_total_study_seconds()), 29, UI.INK, true))
	summary_column.add_child(UI.caption("%d saved sessions" % records.size()))
	add_child(summary)

	add_child(UI.label("Session history", 17, UI.INK, true))
	if records.is_empty():
		var empty := UI.card()
		var empty_column := VBoxContainer.new()
		UI.configure_column(empty_column, 6)
		empty.add_child(empty_column)
		empty_column.add_child(UI.label("Your first record starts here.", 16, UI.INK, true))
		empty_column.add_child(UI.caption("Finish a session and its duration and timestamp will appear in this list."))
		add_child(empty)
	else:
		for record in records:
			if record is Dictionary:
				add_child(_record_card(record))

	add_child(UI.separator())
	add_child(UI.label("Quiz history", 17, UI.INK, true))
	var attempts: Array = SaveStore.get_quiz_attempts()
	if attempts.is_empty():
		add_child(UI.caption("No quiz attempts yet. Try the sample challenge from Quests."))
	else:
		for attempt in attempts:
			if attempt is Dictionary:
				var total: int = int(attempt.get("total", 0))
				var correct: int = int(attempt.get("correct", 0))
				var row := UI.card()
				var column := VBoxContainer.new()
				UI.configure_column(column, 4)
				row.add_child(column)
				column.add_child(UI.label("%d / %d correct" % [correct, total], 16, UI.INK, true))
				column.add_child(UI.caption(str(attempt.get("finished_at", "Date unavailable"))))
				add_child(row)

func _record_card(record: Dictionary) -> Control:
	var panel := UI.card()
	var row := HBoxContainer.new()
	UI.configure_row(row, 10)
	panel.add_child(row)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(column)
	column.add_child(UI.label("Focused session", 15, UI.INK, true))
	column.add_child(UI.caption(str(record.get("finished_at", "Date unavailable"))))
	var duration := UI.label(_format_time(int(record.get("duration_seconds", 0))), 15, UI.MINT, true)
	duration.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(duration)
	return panel

func _format_time(seconds: int) -> String:
	var safe: int = maxi(0, seconds)
	var hours := int(safe / 3600)
	var minutes := int((safe % 3600) / 60)
	if hours > 0:
		return "%d hr %02d min" % [hours, minutes]
	return "%d min" % minutes
