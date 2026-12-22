extends VBoxContainer

const UI = preload("res://scripts/ui/ui_factory.gd")

const ITEMS := {
	"moss_lantern": {"name": "Moss lantern", "description": "A soft light for your little corner.", "symbol": "✦"},
	"paper_crane": {"name": "Paper crane", "description": "A keepsake for a moment of focus.", "symbol": "◇"},
	"fern_pot": {"name": "Fern pot", "description": "A small green friend for the windowsill.", "symbol": "♧"}
}

func _ready() -> void:
	UI.configure_column(self, 14)
	add_child(UI.caption("LITTLE THINGS, EARNED"))
	add_child(UI.heading("Your collection"))
	add_child(UI.caption("Cosmetic keepsakes for the world you're growing."))

	var items: Array = SaveStore.get_collection()
	var count_card := UI.card(Color("#263e34"))
	var count_row := HBoxContainer.new()
	UI.configure_row(count_row, 10)
	count_card.add_child(count_row)
	count_row.add_child(UI.label("Keepsakes found", 15, UI.INK, true))
	UI.add_spacer(count_row)
	count_row.add_child(UI.label("%d / %d" % [items.size(), ITEMS.size()], 16, UI.GOLD, true))
	add_child(count_card)

	for item_id in ITEMS.keys():
		var item: Dictionary = ITEMS[item_id]
		var unlocked := items.has(item_id)
		var panel := UI.card()
		var row := HBoxContainer.new()
		UI.configure_row(row, 12)
		panel.add_child(row)
		var emblem := UI.label(str(item.get("symbol", "◇")), 28, UI.GOLD if unlocked else UI.MUTED, true)
		emblem.custom_minimum_size = Vector2(38, 0)
		emblem.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(emblem)
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation", 3)
		row.add_child(column)
		column.add_child(UI.label(str(item.get("name", "Unknown item")), 15, UI.INK if unlocked else UI.MUTED, true))
		column.add_child(UI.caption(str(item.get("description", "")) if unlocked else "Not found yet"))
		row.add_child(UI.pill("OWNED" if unlocked else "LOCKED", Color("#354c3d") if unlocked else Color("#303a34"), UI.MINT if unlocked else UI.MUTED))
		add_child(panel)

	var note := UI.card()
	var note_column := VBoxContainer.new()
	UI.configure_column(note_column, 5)
	note.add_child(note_column)
	note_column.add_child(UI.label("A world that changes with you", 15, UI.INK, true))
	note_column.add_child(UI.caption("Future rewards will add decorations and character details without affecting study records or quiz results."))
	add_child(note)
