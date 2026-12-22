extends VBoxContainer

const UI = preload("res://scripts/ui/ui_factory.gd")

func _ready() -> void:
	UI.configure_column(self, 14)
	add_child(UI.caption("YOUR SPACE"))
	add_child(UI.heading("Profile & settings"))

	var profile := UI.card(Color("#263e34"))
	var profile_column := VBoxContainer.new()
	UI.configure_column(profile_column, 6)
	profile.add_child(profile_column)
	var avatar := UI.label("✦", 38, UI.GOLD, true)
	avatar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	profile_column.add_child(avatar)
	var name := UI.label("The Quiet Adventurer", 19, UI.INK, true)
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	profile_column.add_child(name)
	var level := UI.caption("Level %d · %d experience" % [SaveStore.get_level(), SaveStore.get_experience()])
	level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	profile_column.add_child(level)
	add_child(profile)

	add_child(UI.label("App preferences", 17, UI.INK, true))
	add_child(_info_card("Sound & atmosphere", "Audio controls will live here when ambient sound is introduced."))
	add_child(_info_card("Graphics & performance", "The project uses the Compatibility renderer and a pixel-art-first 2D scene."))
	add_child(_info_card("Language & accessibility", "Text scaling and additional accessibility options will be added as independent settings."))

	add_child(UI.label("Data & privacy", 17, UI.INK, true))
	add_child(_info_card("Local save", "Your current records, quiz attempts and collection are stored on this device. Cloud backup is not connected in this build."))
	add_child(_info_card("Account", "No account is required for this first local-only milestone."))

func _info_card(title_text: String, detail: String) -> Control:
	var panel := UI.card()
	var column := VBoxContainer.new()
	UI.configure_column(column, 5)
	panel.add_child(column)
	column.add_child(UI.label(title_text, 15, UI.INK, true))
	column.add_child(UI.caption(detail))
	return panel
