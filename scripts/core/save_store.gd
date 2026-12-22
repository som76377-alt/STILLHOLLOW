extends Node

const SAVE_PATH := "user://stillhollow_save.json"
const CURRENT_SCHEMA := 1

var _data: Dictionary = {}

func _ready() -> void:
	_load_data()

func _defaults() -> Dictionary:
	return {
		"schema_version": CURRENT_SCHEMA,
		"coins": 25,
		"experience": 0,
		"records": [],
		"quiz_attempts": [],
		"active_session": {},
		"collection": ["moss_lantern"]
	}

func _load_data() -> void:
	_data = _defaults()
	if not FileAccess.file_exists(SAVE_PATH):
		save()
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("STILLHOLLOW save could not be opened; starting with safe defaults.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_warning("STILLHOLLOW save was invalid; starting with safe defaults.")
		save()
		return
	for key in parsed.keys():
		_data[key] = parsed[key]
	_migrate()
	save()

func _migrate() -> void:
	var version := int(_data.get("schema_version", 0))
	if version < 1:
		_data = _defaults()
	_data["schema_version"] = CURRENT_SCHEMA
	if not _data.get("records") is Array:
		_data["records"] = []
	if not _data.get("quiz_attempts") is Array:
		_data["quiz_attempts"] = []
	if not _data.get("collection") is Array:
		_data["collection"] = ["moss_lantern"]
	if not _data.get("active_session") is Dictionary:
		_data["active_session"] = {}
	_data["coins"] = max(0, int(_data.get("coins", 0)))
	_data["experience"] = max(0, int(_data.get("experience", 0)))

func save() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("STILLHOLLOW could not write its local save.")
		return
	file.store_string(JSON.stringify(_data, "\t"))

func get_coins() -> int:
	return int(_data.get("coins", 0))

func get_experience() -> int:
	return int(_data.get("experience", 0))

func get_level() -> int:
	return 1 + int(get_experience() / 100)

func get_records() -> Array:
	return _data.get("records", [])

func get_quiz_attempts() -> Array:
	return _data.get("quiz_attempts", [])

func get_collection() -> Array:
	return _data.get("collection", [])

func get_total_study_seconds() -> int:
	var total := 0
	for record in get_records():
		if record is Dictionary:
			total += int(record.get("duration_seconds", 0))
	return total

func get_active_session() -> Dictionary:
	return _data.get("active_session", {})

func set_active_session(snapshot: Dictionary) -> void:
	_data["active_session"] = snapshot.duplicate(true)
	save()

func clear_active_session() -> void:
	_data["active_session"] = {}
	save()

func add_session_record(duration_seconds: int) -> Dictionary:
	var safe_duration: int = maxi(0, duration_seconds)
	var record: Dictionary = {
		"id": str(Time.get_ticks_usec()),
		"duration_seconds": safe_duration,
		"finished_at": Time.get_datetime_string_from_system(true),
		"timestamp": int(Time.get_unix_time_from_system())
	}
	var records: Array = get_records().duplicate(true)
	records.push_front(record)
	_data["records"] = records
	_data["coins"] = get_coins() + maxi(1, int(safe_duration / 600))
	_data["experience"] = get_experience() + maxi(1, int(safe_duration / 60))
	save()
	return record

func add_quiz_result(correct: int, total: int) -> void:
	var attempts: Array = get_quiz_attempts().duplicate(true)
	attempts.push_front({
		"correct": maxi(0, correct),
		"total": maxi(0, total),
		"finished_at": Time.get_datetime_string_from_system(true),
		"timestamp": int(Time.get_unix_time_from_system())
	})
	_data["quiz_attempts"] = attempts
	_data["experience"] = get_experience() + maxi(2, correct * 3)
	_data["coins"] = get_coins() + maxi(1, correct)
	save()

func unlock_item(item_id: String) -> void:
	var items: Array = get_collection().duplicate()
	if not items.has(item_id):
		items.append(item_id)
		_data["collection"] = items
		save()
