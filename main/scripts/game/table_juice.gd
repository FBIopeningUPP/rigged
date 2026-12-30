class_name TableJuice
extends Node3D

@export var camera: Camera3D

var _shake_strength: float = 0
var _shake_decay: float = 8.0
var _base_cam_offset: Vector3 = Vector3.ZERO
var _burst_particles: CPUParticles3D

func _ready() -> void:
	if camera == null:
		camera = get_node_or_null("../Camera3D")
	_setup_particles()

func _process(delta: float) -> void:
	if camera == null or _shake_strength <= 0.001:
		return
	
	_shake_strength = maxf(0, _shake_strength - _shake_decay * delta)
	camera.h_offset = randf_range(-_shake_strength, _shake_strength)
	camera.v_offset = randf_range(-_shake_strength, _shake_strength)
	if _shake_strength <= 0.001:
		camera.h_offset = 0
		camera.v_offset = 0

func _setup_particles() -> void:
	_burst_particles = CPUParticles3D.new()
	_burst_particles.emitting = false
	_burst_particles.one_shot = true
	_burst_particles.explosiveness = 0.92
	_burst_particles.amount = 36
	_burst_particles.lifetime = 0.65
	_burst_particles.direction = Vector3.UP
	_burst_particles.spread = 70
	_burst_particles.initial_velocity_min = 2.5
	_burst_particles.initial_velocity_max = 6
	_burst_particles.gravity = Vector3(0, -9.8, 0)
	
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.08, 0.08, 0.08)
	_burst_particles.mesh = mesh
	
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.25, 0.95, 1)
	mat.emission_enabled = true
	mat.emission = Color(0.25, 0.95, 1)
	mat.emission_energy_multiplier = 3
	_burst_particles.material_override = mat
	add_child(_burst_particles)

func shake(intensity: float = 0.15) -> void:
	_shake_strength = maxf(_shake_strength, intensity)

func hitstop(duration: float = 0.06) -> void:
	Engine.time_scale = 0.08
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1

func burst_at(world_pos: Vector3, color: Color = Color(0.25, 0.95, 1), count: int = 36) -> void:
	_burst_particles.global_position = world_pos
	_burst_particles.amount = count
	var mat := _burst_particles.material_override as StandardMaterial3D
	if mat:
		mat.albedo_color = color
		mat.emission = color
	_burst_particles.restart()
	_burst_particles.emitting = true

func spawn_popup(world_pos: Vector3, text: String, color: Color = Color(1, 0.9, 0.25)) -> void:
	var label := Label3D.new()
	label.text = text
	label.modulate = color
	label.font_size = 56
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	add_child(label)
	label.global_position = world_pos + Vector3(0, 0.4, 0)
	
	var tween := create_tween().set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y + 1.1, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "scale", Vector3.ONE * 1.25, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.chain().tween_callback(label.queue_free)

func celebrate_hand(world_pos: Vector3, hand_score: int) -> void:
	if hand_score >= 500:
		burst_at(world_pos, Color(1, 0.15, 0.75), 52)
		shake(0.28)
		hitstop(0.08)
		spawn_popup(world_pos, "+%d INSANE!" % hand_score, Color(1, 0.25, 0.8))
	elif hand_score >= 200:
		burst_at(world_pos, Color(1, 0.85, 0.2), 36)
		shake(0.16)
		spawn_popup(world_pos, "+%d BIG!" % hand_score, Color(1, 0.25, 0.25))
	else:
		burst_at(world_pos, Color(0.25, 0.95, 1), 20)
		shake(0.06)
		spawn_popup(world_pos, "+%d" % hand_score, Color(0.4, 0.95, 1))
