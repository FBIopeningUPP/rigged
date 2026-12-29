class_name CardFX
extends RefCounted

static func spawn_shatter(parent: Node3D, world_pos: Vector3, color: Color = Color(0.7, 0.92, 1)) -> void:
	var particles := CPUParticles3D.new()
	particles.one_shot = true
	particles.explosiveness = 0.95
	particles.amount = 24
	particles.lifetime = 0.7
	particles.direction = Vector3.UP
	particles.spread = 85
	particles.initial_velocity_min = 2
	particles.initial_velocity_max = 5.5
	particles.angular_velocity_min = -360
	particles.angular_velocity_max = 360
	particles.gravity = Vector3(0, -11, 0)
	
	var shard := BoxMesh.new()
	shard.size = Vector3(0.14, 0.02, 0.18)
	particles.mesh= shard
	
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 2
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	particles.material_override = mat
	
	parent.add_child(particles)
	particles.global_position = world_pos
	particles.emitting = true
	
	parent.get_tree().create_timer(1).timeout.connect(particles.queue_free)

static func spawn_burn_ash(parent: Node3D, world_pos: Vector3) -> void:
	spawn_shatter(parent, world_pos, Color(1, 0.35, 0.08))
