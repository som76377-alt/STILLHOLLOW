extends Control

# The Kenney pack is kept as one source archive in assets/. ZIPReader lets the
# game load only the small set of foliage silhouettes it needs at runtime.
const FOLIAGE_ARCHIVE := "res://assets/kenney_foliage-sprites.zip"
const DESIGN_SIZE := Vector2(960.0, 420.0)
const GRASS_IDS := [1, 2, 3, 4, 5, 6, 9, 11, 12, 13, 14, 15, 16, 17, 18, 24]
const FLOWER_IDS := [10, 20, 21, 22, 26, 41, 42]
const SHRUB_IDS := [33, 34, 35, 36, 37, 38, 39, 40, 43, 44, 45, 46, 47, 48]

const GRASS_PALETTE := [
	Color("#477b43"), Color("#5b9149"), Color("#75a94f"),
	Color("#8dbb5d"), Color("#3d7044"), Color("#a1bd68"),
	Color("#648e4b"), Color("#c0c77a")
]
const FLOWER_PALETTE := [
	Color("#f0d98b"), Color("#e9b5a0"), Color("#f4e9c4"),
	Color("#d9a8bd"), Color("#e6c66e")
]

var _textures: Dictionary = {}
var _phase := 0.0
var _asset_count := 0
var _load_error := ""

func _ready() -> void:
	custom_minimum_size = Vector2(0, 270)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_load_foliage()
	queue_redraw()

func _process(delta: float) -> void:
	# A repeating horizontal drift makes the meadow feel continuous rather
	# than like a single static illustration.
	_phase = fposmod(_phase + delta * 18.0, 1200.0)
	queue_redraw()

func is_grassland_ready() -> bool:
	return _asset_count >= 20 and _load_error.is_empty()

func get_loaded_asset_count() -> int:
	return _asset_count

func get_asset_error() -> String:
	return _load_error

func _load_foliage() -> void:
	var archive := ZIPReader.new()
	var error := archive.open(FOLIAGE_ARCHIVE)
	if error != OK:
		_load_error = "Could not open foliage archive (%s)." % error_string(error)
		push_warning(_load_error)
		return

	var required: Array[int] = []
	required.append_array(GRASS_IDS)
	required.append_array(FLOWER_IDS)
	required.append_array(SHRUB_IDS)
	for sprite_id in required:
		var member := "PNG/Flat/sprite_%04d.png" % sprite_id
		var bytes := archive.read_file(member)
		if bytes.is_empty():
			continue
		var source := Image.new()
		if source.load_png_from_buffer(bytes) != OK:
			continue
		var used := source.get_used_rect()
		if used.size.x <= 0 or used.size.y <= 0:
			continue
		var cropped := source.get_region(used)
		_textures[sprite_id] = ImageTexture.create_from_image(cropped)
	_asset_count = _textures.size()
	archive.close()
	if _asset_count < 20:
		_load_error = "Only %d foliage sprites could be loaded." % _asset_count
		push_warning(_load_error)

func _draw() -> void:
	var sx := size.x / DESIGN_SIZE.x
	var sy := size.y / DESIGN_SIZE.y
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(sx, sy))

	# Distant sky, rolling hills and layered meadow floor.
	draw_rect(Rect2(Vector2.ZERO, DESIGN_SIZE), Color("#a9c8b0"))
	draw_rect(Rect2(0, 0, 960, 170), Color("#b9d1b9"))
	draw_circle(Vector2(790, 82), 34, Color("#f0d99b"))
	_polygon([
		Vector2(0, 206), Vector2(105, 126), Vector2(220, 193),
		Vector2(356, 112), Vector2(500, 199), Vector2(650, 128),
		Vector2(790, 190), Vector2(900, 116), Vector2(960, 158),
		Vector2(960, 300), Vector2(0, 300)
	], Color("#789d78"))
	_polygon([
		Vector2(0, 235), Vector2(140, 174), Vector2(265, 232),
		Vector2(400, 166), Vector2(545, 236), Vector2(690, 178),
		Vector2(830, 238), Vector2(960, 190), Vector2(960, 330),
		Vector2(0, 330)
	], Color("#6d9464"))
	draw_rect(Rect2(0, 226, 960, 194), Color("#60834f"))
	draw_rect(Rect2(0, 286, 960, 134), Color("#527746"))

	# Subtle meadow bands create depth without a hard tiled ground edge.
	_polygon([
		Vector2(0, 274), Vector2(210, 248), Vector2(420, 279),
		Vector2(650, 250), Vector2(960, 276), Vector2(960, 420),
		Vector2(0, 420)
	], Color("#668a4d"))
	_polygon([
		Vector2(0, 337), Vector2(210, 315), Vector2(430, 347),
		Vector2(690, 316), Vector2(960, 346), Vector2(960, 420),
		Vector2(0, 420)
	], Color("#476f42"))

	_draw_far_grass()
	_draw_shrubs()
	_draw_mid_grass()
	_draw_flowers()
	_draw_foreground_grass()

	# A few fine ground highlights keep the floor from reading as a flat block.
	for i in range(34):
		var x := fposmod(float(i * 83) - _phase * 0.72, 1010.0) - 25.0
		var y := 300.0 + float((i * 47) % 112)
		draw_line(Vector2(x, y), Vector2(x + 9.0, y - 2.0), Color(0.76, 0.81, 0.48, 0.24), 2.0)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_far_grass() -> void:
	for i in range(72):
		var x := fposmod(float(i * 97) - _phase * 0.38, 1030.0) - 35.0
		var y := 194.0 + float((i * 31) % 72)
		var sprite_id: int = GRASS_IDS[(i * 7 + 2) % GRASS_IDS.size()]
		var scale_value := 0.105 + float((i * 13) % 7) * 0.008
		var tint: Color = GRASS_PALETTE[(i * 3) % GRASS_PALETTE.size()]
		_draw_sprite(sprite_id, Vector2(x, y), scale_value, tint, 0.0)

func _draw_shrubs() -> void:
	for i in range(18):
		var x := fposmod(float(i * 173) - _phase * 0.62, 1120.0) - 70.0
		var y := 250.0 + float((i * 29) % 95)
		var sprite_id: int = SHRUB_IDS[(i * 5 + 1) % SHRUB_IDS.size()]
		var scale_value := 0.13 + float((i * 11) % 5) * 0.018
		var tint := Color("#477448") if i % 2 == 0 else Color("#60894d")
		_draw_sprite(sprite_id, Vector2(x, y), scale_value, tint, 0.0)

func _draw_mid_grass() -> void:
	for i in range(94):
		var x := fposmod(float(i * 79) - _phase * 0.82, 1080.0) - 55.0
		var y := 270.0 + float((i * 37) % 112)
		var sprite_id: int = GRASS_IDS[(i * 11 + 5) % GRASS_IDS.size()]
		var scale_value := 0.14 + float((i * 17) % 8) * 0.012
		var tint: Color = GRASS_PALETTE[(i * 5 + 1) % GRASS_PALETTE.size()]
		_draw_sprite(sprite_id, Vector2(x, y), scale_value, tint, 0.0)

func _draw_flowers() -> void:
	for i in range(31):
		var x := fposmod(float(i * 137) - _phase * 0.92, 1080.0) - 50.0
		var y := 282.0 + float((i * 43) % 122)
		var sprite_id: int = FLOWER_IDS[(i * 3 + 1) % FLOWER_IDS.size()]
		var scale_value := 0.105 + float((i * 7) % 5) * 0.012
		var tint: Color = FLOWER_PALETTE[i % FLOWER_PALETTE.size()]
		_draw_sprite(sprite_id, Vector2(x, y), scale_value, tint, 0.0)

func _draw_foreground_grass() -> void:
	for i in range(82):
		var x := fposmod(float(i * 61) - _phase * 1.18, 1090.0) - 65.0
		var y := 320.0 + float((i * 41) % 115)
		var sprite_id: int = GRASS_IDS[(i * 9 + 3) % GRASS_IDS.size()]
		var scale_value := 0.19 + float((i * 19) % 9) * 0.014
		var tint: Color = GRASS_PALETTE[(i * 7 + 3) % GRASS_PALETTE.size()]
		_draw_sprite(sprite_id, Vector2(x, y), scale_value, tint, 0.0)

func _draw_sprite(sprite_id: int, ground_position: Vector2, scale_value: float, tint: Color, rotation: float) -> void:
	var texture := _textures.get(sprite_id) as Texture2D
	if texture == null:
		return
	var texture_size := texture.get_size() * scale_value
	var position := ground_position - Vector2(texture_size.x * 0.5, texture_size.y)
	var destination := Rect2(position, texture_size)
	draw_set_transform(ground_position, rotation, Vector2.ONE)
	draw_texture_rect(texture, Rect2(-texture_size.x * 0.5, -texture_size.y, texture_size.x, texture_size.y), false, tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _polygon(points: Array[Vector2], color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)
