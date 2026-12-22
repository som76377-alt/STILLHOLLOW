extends Node

signal updated

var _active := false
var _paused := false
var _base_elapsed := 0
var _anchor_msec := 0
var _recovered := false
var _checkpoint_timer: Timer

func _ready() -> void:
	_checkpoint_timer = Timer.new()
	_checkpoint_timer.wait_time = 5.0
	_checkpoint_timer.one_shot = false
	_checkpoint_timer.timeout.connect(_checkpoint)
	add_child(_checkpoint_timer)
	_checkpoint_timer.start()
	var snapshot := SaveStore.get_active_session()
	if bool(snapshot.get("active", false)):
		_base_elapsed = max(0, int(snapshot.get("elapsed_seconds", 0)))
		_active = true
		_paused = true
		_recovered = true

func is_active() -> bool:
	return _active

func is_running() -> bool:
	return _active and not _paused

func was_recovered() -> bool:
	return _recovered

func elapsed_seconds() -> int:
	if not is_running():
		return _base_elapsed
	return _base_elapsed + int((Time.get_ticks_msec() - _anchor_msec) / 1000.0)

func start() -> void:
	_base_elapsed = 0
	_active = true
	_paused = false
	_recovered = false
	_anchor_msec = Time.get_ticks_msec()
	_checkpoint()
	updated.emit()

func pause() -> void:
	if not is_running():
		return
	_base_elapsed = elapsed_seconds()
	_paused = true
	_checkpoint()
	updated.emit()

func resume() -> void:
	if not _active or not _paused:
		return
	_paused = false
	_recovered = false
	_anchor_msec = Time.get_ticks_msec()
	_checkpoint()
	updated.emit()

func finish() -> int:
	var duration := elapsed_seconds()
	_active = false
	_paused = false
	_base_elapsed = 0
	_recovered = false
	SaveStore.clear_active_session()
	updated.emit()
	return duration

func discard() -> void:
	_active = false
	_paused = false
	_base_elapsed = 0
	_recovered = false
	SaveStore.clear_active_session()
	updated.emit()

func _checkpoint() -> void:
	if not _active:
		return
	SaveStore.set_active_session({
		"active": true,
		"elapsed_seconds": elapsed_seconds(),
		"saved_at_unix": int(Time.get_unix_time_from_system()),
		"recovered": _recovered
	})
