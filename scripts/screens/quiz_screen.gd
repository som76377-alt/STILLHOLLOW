extends VBoxContainer

signal quiz_finished

const UI = preload("res://scripts/ui/ui_factory.gd")

var _question_index := 0
var _correct := 0
var _answered := false
var _question_label: Label
var _feedback_label: Label
var _options_box: VBoxContainer
var _continue_button: Button

const QUESTIONS := [
	{
		"question": "Which part of a plant mainly absorbs water from the soil?",
		"options": ["Leaves", "Roots", "Flowers", "Stem"],
		"answer": 1,
		"explanation": "Roots absorb water and minerals from the soil. Leaves mainly make food using light."
	},
	{
		"question": "What is 3/4 written as a decimal?",
		"options": ["0.25", "0.5", "0.75", "1.25"],
		"answer": 2,
		"explanation": "3 divided by 4 is 0.75."
	},
	{
		"question": "Which quantity is measured in newtons?",
		"options": ["Mass", "Force", "Time", "Temperature"],
		"answer": 1,
		"explanation": "The newton is the SI unit of force."
	}
]

func _ready() -> void:
	UI.configure_column(self, 14)
	add_child(UI.caption("KNOWLEDGE GARDEN"))
	add_child(UI.heading("A tiny practice quiz"))
	add_child(UI.caption("Sample questions · Your result is saved locally."))

	var progress := UI.card(Color("#263e34"))
	var progress_column := VBoxContainer.new()
	UI.configure_column(progress_column, 6)
	progress.add_child(progress_column)
	progress_column.add_child(UI.label("QUESTION %d OF %d" % [_question_index + 1, QUESTIONS.size()], 10, UI.MINT, true))
	_question_label = UI.label("", 19, UI.INK, true)
	progress_column.add_child(_question_label)
	add_child(progress)

	_options_box = VBoxContainer.new()
	UI.configure_column(_options_box, 8)
	add_child(_options_box)

	var feedback_card := UI.card()
	_feedback_label = UI.label("Choose an answer to see an explanation.", 13, UI.MUTED)
	feedback_card.add_child(_feedback_label)
	add_child(feedback_card)

	_continue_button = UI.button("Next question", true)
	_continue_button.disabled = true
	_continue_button.pressed.connect(_next_question)
	add_child(_continue_button)
	_render_question()

func _render_question() -> void:
	_answered = false
	var question: Dictionary = QUESTIONS[_question_index]
	_question_label.text = str(question["question"])
	for child in _options_box.get_children():
		child.queue_free()
	for index in range(question["options"].size()):
		var option_button := UI.button(str(question["options"][index]), false)
		option_button.pressed.connect(_choose_answer.bind(index))
		_options_box.add_child(option_button)
	_feedback_label.text = "Choose an answer to see an explanation."
	_feedback_label.add_theme_color_override("font_color", UI.MUTED)
	_continue_button.disabled = true
	_continue_button.text = "Next question" if _question_index < QUESTIONS.size() - 1 else "Finish quiz"

func _choose_answer(index: int) -> void:
	if _answered:
		return
	_answered = true
	var question: Dictionary = QUESTIONS[_question_index]
	var correct_index := int(question["answer"])
	if index == correct_index:
		_correct += 1
		_feedback_label.text = "That's right. " + str(question["explanation"])
		_feedback_label.add_theme_color_override("font_color", UI.MINT)
	else:
		_feedback_label.text = "Not quite. " + str(question["explanation"])
		_feedback_label.add_theme_color_override("font_color", UI.GOLD)
	for child in _options_box.get_children():
		if child is Button:
			child.disabled = true
	_continue_button.disabled = false

func _next_question() -> void:
	if _question_index < QUESTIONS.size() - 1:
		_question_index += 1
		_render_question()
		return
	SaveStore.add_quiz_result(_correct, QUESTIONS.size())
	_show_result()

func _show_result() -> void:
	for child in get_children():
		child.queue_free()
	add_child(UI.caption("CHALLENGE COMPLETE"))
	add_child(UI.heading("Well done."))
	var result := UI.card(Color("#263e34"))
	var column := VBoxContainer.new()
	UI.configure_column(column, 8)
	result.add_child(column)
	column.add_child(UI.label("%d / %d correct" % [_correct, QUESTIONS.size()], 28, UI.MINT, true))
	column.add_child(UI.caption("Your result has been added to Records. This is a small built-in sample quiz, not an AI-generated assessment."))
	add_child(result)
	var done := UI.button("Back to quests", true)
	done.pressed.connect(func(): quiz_finished.emit())
	add_child(done)
