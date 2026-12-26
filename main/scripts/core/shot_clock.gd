class_name ShotClock
extends Node

signal time_updated(time_left: float, max_time: float)
signal urgent_warning(seconds_left: int)
signal expired()

@export var default_duration: float = 15

var time_left: float = 0
var max_time: float = 15
var is_running: bool = false
var _last_whole_second: int = -1

func _process(delta: float) -> void:
	if not is_running:
		return
	time_left = maxf(0, time_left - delta)
	time_updated.emit(time_left, max_time)
	
	var whole := ceili(time_left)
	if whole <= 5 and whole > 0 and whole != _last_whole_second:
		_last_whole_second = whole
		urgent_warning.emit(whole)
	if time_left <= 0:
		is_running = false
		expired.emit()

func start(duration: float = -1) -> void:
	max_time = default_duration if duration <= 0 else duration
	time_left = max_time
	_last_whole_second = -1
	is_running = true
	time_updated.emit(time_left, max_time)

func pause() -> void:
	is_running = false

func resume() -> void:
	if time_left > 0:
		is_running = true

func stop() -> void:
	is_running = false
	time_left = 0
	time_updated.emit(0, max_time)
