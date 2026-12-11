class_name ChipStack3D
extends Node3D

const MAX_CHIPS := 20
const POINTS_PER_CHIP := 50
const CHIP_HEIGHT := .09

var chips: Array[MeshInstance3D] = []

func _ready() -> void:
	_create_chips()
	update_score(0)

func _create_chips() -> void:
	for i in range(MAX_CHIPS):
		var chip := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.32
		mesh.bottom_radius = 0.32
		mesh.height = 0.07
		mesh.radial_segments = 32
		
		chip.mesh = mesh
		chip.position.y = i * CHIP_HEIGHT
		chip.scale = Vector3.ZERO
		
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.85, 0.12, 0.16)
		material.metallic = 0.15
		material.roughness = 0.35
		
		chip.material_override = material
		
		add_child(chip)
		chips.append(chip)
	
func update_score(score: int) -> void:
	var visible_count := clampi(
		ceili(float(score) / POINTS_PER_CHIP),
		0,
		MAX_CHIPS
	)
	for i in range(chips.size()):
		var chip := chips[i]
		var target_scale := Vector3.ONE if i < visible_count else Vector3.ZERO
		var tween:= create_tween()
		tween.set_trans(Tween.TRANS_BACK)
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(chip, "scale", target_scale, 0.2)
