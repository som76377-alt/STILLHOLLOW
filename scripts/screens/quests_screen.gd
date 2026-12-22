extends VBoxContainer

signal quiz_requested

const UI = preload("res://scripts/ui/ui_factory.gd")

func _ready() -> void:
	UI.configure_column(self, 14)
	add_child(UI.caption("YOUR PATH"))
	add_child(UI.heading("Quests & challenges"))
	add_child(UI.caption("A few gentle goals to help you find your rhythm."))

	var daily := _quest_card("TODAY", "A fresh beginning", "Complete one focused session and make a little progress.", "Reward  +5 coins", UI.MINT)
	add_child(daily)
	var weekly := _quest_card("THIS WEEK", "Keep the thread", "Build a steady routine across the week. One day at a time.", "Reward  A new keepsake", UI.GOLD)
	add_child(weekly)

	var quiz := UI.card(Color("#2a3d35"))
	var quiz_column := VBoxContainer.new()
	UI.configure_column(quiz_column, 8)
	quiz.add_child(quiz_column)
	quiz_column.add_child(UI.pill("KNOWLEDGE GARDEN", Color("#3a5141"), UI.MINT))
	quiz_column.add_child(UI.label("A tiny practice quiz", 19, UI.INK, true))
	quiz_column.add_child(UI.caption("Try a short sample challenge. Your score is saved in Records."))
	var quiz_button := UI.button("Open quiz   →", true)
	quiz_button.pressed.connect(func(): quiz_requested.emit())
	quiz_column.add_child(quiz_button)
	add_child(quiz)

	var note := UI.card()
	var note_column := VBoxContainer.new()
	UI.configure_column(note_column, 5)
	note.add_child(note_column)
	note_column.add_child(UI.label("More quests are on the way", 15, UI.INK, true))
	note_column.add_child(UI.caption("Daily streaks, topic goals and adaptive challenges will be added as separate modules."))
	add_child(note)

func _quest_card(period: String, title_text: String, description: String, reward: String, accent: Color) -> Control:
	var panel := UI.card()
	var column := VBoxContainer.new()
	UI.configure_column(column, 7)
	panel.add_child(column)
	column.add_child(UI.label(period, 10, accent, true))
	column.add_child(UI.label(title_text, 18, UI.INK, true))
	column.add_child(UI.caption(description))
	column.add_child(UI.label(reward, 12, accent, true))
	return panel
