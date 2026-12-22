extends VBoxContainer

signal finished

const UI = preload("res://scripts/ui/ui_factory.gd")

var _time_label: Label
var _status_label: Label
var _pause_button: Button
var _ticker: Timer

func _ready() -> void:
	UI.configure_column(self, 14)
	if not SessionClock.is_active():
		SessionClock.start()

	add_child(UI.caption("FOCUS SESSION"))
	add_child(UI.heading("Make this time yours."))
	var timer_card := UI.card(Color("#263e34"))
	var timer_column := VBoxContainer.new()
	timer_column.alignment = BoxContainer.ALIGNMENT_CENTER
	timer_column.add_theme_constant_override("separation", 12)
	timer_card.add_child(timer_column)
	_status_label = UI.label("A quiet moment, just for you.", 13, UI.MUTED)
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_column.add_child(_status_label)
	_time_label = UI.label("00:00:00", 44, UI.INK, true)
	_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_time_label.add_theme_font_size_override("font_size", 44)
	timer_column.add_child(_time_label)
	timer_column.add_child(UI.caption("HOURS     MINUTES     SECONDS"))
	add_child(timer_card)

	var environment := UI.card()
	var environment_column := VBoxContainer.new()
	UI.configure_column(environment_column, 5)
	environment.add_child(environment_column)
	environment_column.add_child(UI.label("Stay with one small task", 16, UI.INK, true))
	environment_column.add_child(UI.caption("You can pause whenever you need. Your session is saved locally in checkpoints."))
	add_child(environment)

	var controls := HBoxContainer.new()
	UI.configure_row(controls, 10)
	_pause_button = UI.button("Pause", false)
	_pause_button.pressed.connect(_toggle_pause)
	controls.add_child(_pause_button)
	var end_button := UI.button("Finish & save", true)
	end_button.pressed.connect(_finish_session)
	controls.add_child(end_button)
	add_child(controls)

	var back_button := UI.button("Discard this session", false)
	back_button.pressed.connect(_discard_session)
	add_child(back_button)

	_ticker = Timer.new()
	_ticker.wait_time = 1.0
	_ticker.timeout.connect(_refresh_timer)
	add_child(_ticker)
	_ticker.start()
	_refresh_timer()

func _refresh_timer() -> void:
	var seconds := SessionClock.elapsed_seconds()
	var hours := int(seconds / 3600)
	var minutes := int((seconds % 3600) / 60)
	var remainder := seconds % 60
	_time_label.text = "%02d:%02d:%02d" % [hours, minutes, remainder]
	if SessionClock.was_recovered():
		_status_label.text = "Session recovered · paused for review"
	elif SessionClock.is_running():
		_status_label.text = "Your focus time is being counted."
	else:
		_status_label.text = "Paused · take your time."
	_pause_button.text = "Pause" if SessionClock.is_running() else "Resume"

func _toggle_pause() -> void:
	if SessionClock.is_running():
		SessionClock.pause()
	else:
		SessionClock.resume()
	_refresh_timer()

func _finish_session() -> void:
	var seconds := SessionClock.finish()
	if seconds > 0:
		SaveStore.add_session_record(seconds)
	finished.emit()

func _discard_session() -> void:
	SessionClock.discard()
	finished.emit()
