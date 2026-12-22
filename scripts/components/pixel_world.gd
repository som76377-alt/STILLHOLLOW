extends Control

var _phase := 0.0

func _ready() -> void:
	custom_minimum_size = Vector2(0, 258)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	_phase += delta
	if _phase >= 0.35:
		_phase = 0.0
		queue_redraw()

func _draw() -> void:
	var sx := size.x / 480.0
	var sy := size.y / 258.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(sx, sy))
	_px(0, 0, 480, 258, Color("#7c9b8a"))
	_px(0, 0, 480, 112, Color("#8eaa96"))
	_px(0, 112, 480, 45, Color("#b6b88d"))
	_px(0, 157, 480, 101, Color("#647d58"))
	# Distant hills
	draw_colored_polygon(PackedVector2Array([Vector2(0, 128), Vector2(64, 66), Vector2(126, 121), Vector2(194, 72), Vector2(278, 137), Vector2(354, 82), Vector2(480, 132), Vector2(480, 190), Vector2(0, 190)]), Color("#547868"))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 150), Vector2(88, 108), Vector2(163, 153), Vector2(248, 103), Vector2(332, 157), Vector2(403, 112), Vector2(480, 157), Vector2(480, 206), Vector2(0, 206)]), Color("#6f8a68"))
	# Pixel clouds and sun
	_px(54, 35, 24, 8, Color("#e0ddbd"))
	_px(43, 43, 48, 8, Color("#e0ddbd"))
	_px(332, 42, 34, 8, Color("#e0ddbd"))
	_px(322, 50, 54, 8, Color("#e0ddbd"))
	_px(402, 25, 27, 27, Color("#e6c783"))
	_px(396, 21, 39, 8, Color("#e6c783"))
	_px(409, 52, 24, 8, Color("#e6c783"))
	# Ground layers and path
	_px(0, 177, 480, 81, Color("#526e4e"))
	_px(0, 192, 480, 66, Color("#405e48"))
	draw_colored_polygon(PackedVector2Array([Vector2(195, 258), Vector2(232, 189), Vector2(277, 189), Vector2(326, 258)]), Color("#b4a477"))
	_px(218, 219, 55, 10, Color("#c5b58a"))
	_px(210, 240, 75, 8, Color("#c5b58a"))
	# Cottage
	draw_colored_polygon(PackedVector2Array([Vector2(65, 159), Vector2(118, 113), Vector2(175, 159)]), Color("#765242"))
	_px(77, 158, 80, 53, Color("#dfc995"))
	_px(88, 169, 17, 18, Color("#78928a"))
	_px(128, 169, 17, 18, Color("#78928a"))
	_px(111, 185, 19, 26, Color("#81583d"))
	_px(92, 173, 9, 5, Color("#d7e1c6"))
	_px(132, 173, 9, 5, Color("#d7e1c6"))
	_px(103, 151, 28, 7, Color("#a16d50"))
	# Trees at both edges
	_tree(24, 141, 0.9)
	_tree(418, 135, 1.1)
	_tree(370, 169, 0.72)
	_tree(181, 178, 0.58)
	# Shrubs, flowers and stepping stones
	_px(22, 205, 43, 15, Color("#42684b"))
	_px(345, 202, 58, 16, Color("#456c4d"))
	_px(44, 203, 7, 7, Color("#d8c786"))
	_px(380, 199, 7, 7, Color("#d8c786"))
	_px(310, 225, 6, 6, Color("#e8d49a"))
	_px(155, 225, 7, 7, Color("#d6a27b"))
	# Little character
	var bob := int(sin(_phase * 2.0) * 2.0)
	_px(250, 178 + bob, 25, 22, Color("#473c35"))
	_px(253, 161 + bob, 19, 19, Color("#e8c79c"))
	_px(249, 156 + bob, 27, 8, Color("#a65f4e"))
	_px(250, 154 + bob, 25, 5, Color("#d18b64"))
	_px(258, 167 + bob, 3, 3, Color("#463b34"))
	_px(267, 167 + bob, 3, 3, Color("#463b34"))
	_px(249, 187 + bob, 9, 13, Color("#799c7a"))
	_px(265, 187 + bob, 9, 13, Color("#799c7a"))
	_px(250, 198 + bob, 7, 7, Color("#59483c"))
	_px(266, 198 + bob, 7, 7, Color("#59483c"))
	# Warm window lights
	_px(91, 174, 10, 7, Color("#f0d59a"))
	_px(132, 174, 10, 7, Color("#f0d59a"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _px(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)

func _tree(x: float, y: float, scale_value: float) -> void:
	var s := scale_value
	_px(x + 16.0 * s, y + 28.0 * s, 10.0 * s, 32.0 * s, Color("#674d3c"))
	_px(x + 2.0 * s, y + 8.0 * s, 38.0 * s, 28.0 * s, Color("#385e49"))
	_px(x + 9.0 * s, y, 27.0 * s, 27.0 * s, Color("#4d7656"))
	_px(x, y + 23.0 * s, 42.0 * s, 19.0 * s, Color("#456b50"))
	_px(x + 8.0 * s, y + 8.0 * s, 7.0 * s, 7.0 * s, Color("#6e9164"))
