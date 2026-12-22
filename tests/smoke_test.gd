extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _fail(message: String) -> void:
	push_error(message)
	quit(1)

func _run_smoke_test() -> void:
	if root.get_node_or_null("SaveStore") == null:
		_fail("Smoke test failed: SaveStore autoload did not initialise.")
		return
	if root.get_node_or_null("SessionClock") == null:
		_fail("Smoke test failed: SessionClock autoload did not initialise.")
		return
	if int(ProjectSettings.get_setting("display/window/size/viewport_width")) != 1280:
		_fail("Smoke test failed: high-resolution landscape width is not 1280.")
		return
	if int(ProjectSettings.get_setting("display/window/size/viewport_height")) != 720:
		_fail("Smoke test failed: high-resolution landscape height is not 720.")
		return
	if str(ProjectSettings.get_setting("display/window/stretch/aspect")) != "expand":
		_fail("Smoke test failed: viewport does not expand to fill differing screen ratios.")
		return
	var packed := load("res://scenes/app_root.tscn") as PackedScene
	if packed == null:
		_fail("Smoke test failed: main scene could not be loaded.")
		return
	var app := packed.instantiate()
	root.add_child(app)
	await process_frame
	if not app.has_method("show_page") or not app.has_method("get_active_screen"):
		_fail("Smoke test failed: app root navigation API is missing.")
		return
	for page in ["Home", "Quests", "Records", "Collection", "Profile", "Quiz", "Session"]:
		app.call("show_page", page)
		await process_frame
		var active: Control = app.call("get_active_screen")
		if active == null or active.get_script() == null:
			_fail("Smoke test failed: screen did not instantiate: " + page)
			return
	for page in ["Home", "Quests", "Records", "Collection", "Profile"]:
		if app.get_node_or_null("Navigation_" + page) == null:
			_fail("Smoke test failed: missing corner navigation for " + page)
			return
	var world_script: Script = load("res://scripts/components/pixel_world.gd")
	var world: Control = world_script.new() as Control
	root.add_child(world)
	await process_frame
	if not world.call("is_grassland_ready"):
		_fail("Smoke test failed: foliage archive did not load: " + str(world.call("get_asset_error")))
		return
	if int(world.call("get_loaded_asset_count")) < 20:
		_fail("Smoke test failed: too few foliage sprites loaded.")
		return
	print("STILLHOLLOW smoke test passed: 1280x720 landscape, navigation, all screens, and runtime foliage loading.")
	quit(0)
