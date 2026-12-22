extends SceneTree

func _initialize() -> void:
	var archive := ZIPReader.new()
	var error := archive.open("res://assets/kenney_foliage-sprites.zip")
	if error != OK:
		push_error("Could not open Kenney foliage archive: %s" % error)
		quit(1)
		return
	var entries := archive.get_files()
	print("FOLIAGE_ARCHIVE_ENTRIES_BEGIN")
	for path in entries:
		if path.to_lower().ends_with(".png") or path.to_lower().ends_with(".svg"):
			var bytes := archive.read_file(path)
			print("FOLIAGE_ASSET: %s | %d bytes" % [path, bytes.size()])
	print("FOLIAGE_ARCHIVE_ENTRIES_END")
	archive.close()
	quit(0)
