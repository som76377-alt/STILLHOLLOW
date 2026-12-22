extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var packed := load("res://scenes/app_root.tscn") as PackedScene
	if packed == null:
		push_error("Smoke test failed: main scene could not be loaded.")
		quit(1)
		return
	var app := packed.instantiate()
	root.add_child(app)
	await process_frame
	if not app.has_method("show_page"):
		push_error("Smoke test failed: app root does not expose navigation.")
		quit(1)
		return
	for page in ["Home", "Quests", "Records", "Collection", "Profile", "Quiz", "Session"]:
		app.call("show_page", page)
		await process_frame
		if app.get_child_count() < 2:
			push_error("Smoke test failed while switching to: " + page)
			quit(1)
			return
	print("STILLHOLLOW smoke test passed: scene loaded and all screen modules instantiated.")
	quit(0)
