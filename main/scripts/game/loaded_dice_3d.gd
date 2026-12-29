class_name LoadedDice3D
extends Node3D

signal rolled(result_text: String, bonus_chips: int, bonus_mult: int, suspicion_delta: int)

@onready var area: Area3D = $Area3D
@onready var mesh: MeshInstance3D = $Mesh

const DIE_HALF := 0.175
const PIP_OFFSET := 0.088
const PIP_RADIUS := 0.032

var used_this_round: bool = false
var rest_pos: Vector3
var roll_tween: Tween

func _ready() -> void:
	rest_pos = position
	scale = Vector3.ONE
	_setup_visuals()
	area.input_event.connect(_on_input_event)

func _setup_visuals() -> void:
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.58, 0.08, 0.09, 1.0)
	body_mat.roughness = 0.22
	body_mat.metallic = 0.08
	body_mat.clearcoat_enabled = true
	body_mat.clearcoat = 0.6
	mesh.material_override = body_mat

	var pip_mat := StandardMaterial3D.new()
	pip_mat.albedo_color = Color(0.96, 0.9, 0.72, 1.0)
	pip_mat.roughness = 0.35
	pip_mat.metallic = 0.1

	var pip_mesh := SphereMesh.new()
	pip_mesh.radius = PIP_RADIUS
	pip_mesh.height = PIP_RADIUS * 2.0
	pip_mesh.radial_segments = 12
	pip_mesh.rings = 6

	var layouts := {
		1: [Vector2(0, 0)],
		2: [Vector2(-1, -1), Vector2(1, 1)],
		3: [Vector2(-1, -1), Vector2(0, 0), Vector2(1, 1)],
		4: [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)],
		5: [Vector2(-1, -1), Vector2(1, -1), Vector2(0, 0), Vector2(-1, 1), Vector2(1, 1)],
		6: [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 0), Vector2(1, 0), Vector2(-1, 1), Vector2(1, 1)],
	}

	var faces := [
		{"value": 1, "normal": Vector3.UP, "u": Vector3.RIGHT, "v": Vector3.BACK},
		{"value": 6, "normal": Vector3.DOWN, "u": Vector3.RIGHT, "v": Vector3.FORWARD},
		{"value": 2, "normal": Vector3.FORWARD, "u": Vector3.LEFT, "v": Vector3.UP},
		{"value": 5, "normal": Vector3.BACK, "u": Vector3.RIGHT, "v": Vector3.UP},
		{"value": 3, "normal": Vector3.RIGHT, "u": Vector3.FORWARD, "v": Vector3.UP},
		{"value": 4, "normal": Vector3.LEFT, "u": Vector3.BACK, "v": Vector3.UP},
	]

	for face in faces:
		var n: Vector3 = face["normal"]
		var u: Vector3 = face["u"]
		var v: Vector3 = face["v"]
		for pt in layouts[face["value"]]:
			var pip := MeshInstance3D.new()
			pip.mesh = pip_mesh
			pip.material_override = pip_mat
			pip.scale = Vector3.ONE - n.abs() * 0.65
			pip.position = n * DIE_HALF + u * (pt.x * PIP_OFFSET) + v * (pt.y * PIP_OFFSET)
			add_child(pip)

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
	roll_tween = create_tween()
	roll_tween.set_parallel(true)
	roll_tween.tween_property(self, "position:y", rest_pos.y + 0.65, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	roll_tween.tween_property(self, "position:y", rest_pos.y, 0.25).set_delay(0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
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
			rolled.emit("DICE: JACKPOT! +60 Chips & +3 Mult!", 60, 3, 20)
