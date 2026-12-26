class_name FloorThemeController
extends Node

signal floor_changed(floor_number: int, floor_name: String)

@export var table_felt_mesh: MeshInstance3D
@export var key_light: Light3D
@export var world_env: WorldEnvironment

const FLOORS := [
	{
		"name": "Back-Alley Dive",
		"felt": Color(0.06, 0.32, 0.18),
		"light": Color(1.0, 0.85, 0.62),
		"energy": 1.2,
		"ambient": Color(0.08, 0.14, 0.10),
	},
	{
		"name": "Neon Penthouse",
		"felt": Color(0.18, 0.06, 0.34),
		"light": Color(0.35, 0.92, 1.0),
		"energy": 1.6,
		"ambient": Color(0.12, 0.05, 0.22),
	},
	{
		"name": "The Vault",
		"felt": Color(0.12, 0.10, 0.12),
		"light": Color(1.0, 0.22, 0.22),
		"energy": 2.0,
		"ambient": Color(0.18, 0.04, 0.06),
	},
	{
		"name": "Endless Overdrive",
		"felt": Color(0.24, 0.16, 0.04),
		"light": Color(1.0, 0.82, 0.25),
		"energy": 2.4,
		"ambient": Color(0.20, 0.12, 0.02),
	},
]

var _current_floor: int = -1

func _ready() -> void:
	if table_felt_mesh == null:
		table_felt_mesh = get_node_or_null("../Felt")
	if key_light == null:
		key_light = get_node_or_null("../DirectionalLight3D")
	if world_env == null:
		world_env = get_node_or_null("../WorldEnvironment")

func apply_for_round(round_number: int, instant: bool = false) -> void:
	var floor_idx := mini(int((round_number - 1) / 3), FLOORS.size() - 1)
	if floor_idx == _current_floor:
		return
	_current_floor = floor_idx
	var theme: Dictionary = FLOORS[floor_idx]
	var duration := 0.1 if instant else 1.2
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	if table_felt_mesh:
		var mat := table_felt_mesh.get_active_material(0)
		if mat is StandardMaterial3D:
			var unique_mat := mat.duplicate() as StandardMaterial3D
			table_felt_mesh.set_surface_override_material(0, unique_mat)
			tween.tween_property(unique_mat, "albedo_color", theme["felt"], duration)
	if key_light:
		tween.tween_property(key_light, "light_color", theme["light"], duration)
		tween.tween_property(key_light, "light_energy", theme["energy"], duration)
	if world_env and world_env.environment:
		tween.tween_property(world_env.environment, "ambient_light_color", theme["ambient"], duration)
	floor_changed.emit(floor_idx + 1, theme["name"])
