class_name Dealer3D
extends Node3D

@onready var body: Node3D = $Body
@onready var mood_light: OmniLight3D = $MoodLight

var rest_pos: Vector3
var idle_time: float = 0
var react_tween: Tween

func _ready() -> void:
	rest_pos = position

func _process(delta: float) -> void:
	idle_time += delta
	body.position.y = sin(idle_time * 2) * 0.04

func set_suspicion(suspicion: int) -> void:
	var t := clampf(float(suspicion) / 100, 0, 1)
	mood_light.light_color = Color(0.2, 0.9, 1).lerp(Color(1, 0.1, 0.15), t)
	mood_light.light_energy = 1 + t * 2.5

func react_slam() -> void:
	if react_tween and react_tween.is_valid():
		react_tween.kill()
	react_tween = create_tween()
	react_tween.tween_property(self, "position", rest_pos + Vector3(0, 0.15, 0.35), 0.12)
	react_tween.tween_property(self, "position", rest_pos, 0.35).set_trans(Tween.TRANS_BACK)

func react_boss_lean(is_boss: bool) -> void:
	if react_tween and react_tween.is_valid():
		react_tween.kill()
	var target := rest_pos + Vector3(0, 0, 0.25) if is_boss else rest_pos
	react_tween = create_tween()
	react_tween.tween_property(self, "position", target, 0.5).set_trans(Tween.TRANS_CUBIC)
