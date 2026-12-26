class_name LoadedDice3D
extends Node3D

signal rolled(result_text: String, bonus_chips: int, bonus_mult: int, suspicion_delta: int)

@onready var area: Area3D = $Area3D

var used_this_round: bool = false
var rest_pos: Vector3
var roll_tween: Tween

func _ready() -> void:
	rest_pos = position
	scale = Vector3.ONE
	area.input_event.connect(_on_input_event)

func reset_round() -> void:
	used_this_round = false
	position = rest_pos
	rotation_degrees = Vector3.ZERO
	
func _on_input_event(_camera: Node, event: InputEvent, _pos: Vector3, _normal: Vector3, _idx: int) -> void:
	if used_this_round:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_roll()
	
func _roll() -> void:
	used_this_round = true
	if roll_tween and roll_tween.is_valid():
		roll_tween.kill()
	roll_tween = create_tween().set_parallel(true)
	roll_tween.tween_property(self, "position:y", rest_pos.y + 0.6, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	roll_tween.tween_property(self, "rotation_degrees", Vector3(360, 540, 180), 0.45).set_trans(Tween.TRANS_CUBIC)
	
	await roll_tween.finished
	
	var roll := randi_range(1, 6)
	match roll:
		1, 2:
			rolled.emit("DICE: Snake eyes! +30% Suspicion", 0, 0, 30)
		3, 4:
			rolled.emit("DICE: +40 Chips!", 40, 0, 10)
		5:
			rolled.emit("DICE: +3 Mult!", 0, 3, 15)
		6:
			rolled.emit("DICE: JACPOT! +60 Chips & +3 Mult!", 60, 3, 20)
