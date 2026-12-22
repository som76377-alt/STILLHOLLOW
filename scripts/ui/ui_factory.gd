extends RefCounted
class_name UIFactory

const BG := Color("#172923")
const PANEL := Color("#21372f")
const PANEL_LIGHT := Color("#2b4438")
const EDGE := Color("#496452")
const INK := Color("#f1ecd9")
const MUTED := Color("#b4c0a8")
const MINT := Color("#a8c58e")
const GOLD := Color("#e2bd72")
const CLAY := Color("#bd8061")

static func label(value: String, size: int = 16, color: Color = INK, bold: bool = false) -> Label:
	var result := Label.new()
	result.text = value
	result.add_theme_font_size_override("font_size", size)
	result.add_theme_color_override("font_color", color)
	if bold:
		result.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0))
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return result

static func heading(value: String) -> Label:
	return label(value, 25, INK, true)

static func caption(value: String) -> Label:
	return label(value, 12, MUTED)

static func card(background: Color = PANEL) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = EDGE
	style.set_border_width_all(1)
	style.set_corner_radius_all(18)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", style)
	return panel

static func button(value: String, primary: bool = false) -> Button:
	var result := Button.new()
	result.text = value
	result.custom_minimum_size = Vector2(0, 52)
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	result.focus_mode = Control.FOCUS_NONE
	result.add_theme_font_size_override("font_size", 15)
	result.add_theme_color_override("font_color", BG if primary else INK)
	result.add_theme_color_override("font_hover_color", BG if primary else INK)
	result.add_theme_color_override("font_pressed_color", BG if primary else INK)
	var normal := StyleBoxFlat.new()
	normal.bg_color = MINT if primary else PANEL_LIGHT
	normal.border_color = MINT if primary else EDGE
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(15)
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#b8d39f") if primary else Color("#385544")
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#8eae78") if primary else Color("#1b2d26")
	result.add_theme_stylebox_override("normal", normal)
	result.add_theme_stylebox_override("hover", hover)
	result.add_theme_stylebox_override("pressed", pressed)
	result.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return result

static func pill(value: String, background: Color = PANEL_LIGHT, foreground: Color = MINT) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.set_corner_radius_all(12)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	panel.add_child(label(value, 11, foreground, true))
	return panel

static func separator() -> HSeparator:
	var line := HSeparator.new()
	line.add_theme_color_override("separator", EDGE)
	return line

static func add_spacer(parent: Control, expand: bool = true) -> Control:
	var spacer := Control.new()
	if expand:
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(spacer)
	return spacer

static func configure_column(column: VBoxContainer, gap: int = 12) -> void:
	column.add_theme_constant_override("separation", gap)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL

static func configure_row(row: HBoxContainer, gap: int = 10) -> void:
	row.add_theme_constant_override("separation", gap)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
