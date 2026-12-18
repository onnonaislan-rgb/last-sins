extends CharacterBody3D

signal health_changed(current_hp: float, max_hp: float)
signal defeated

@export var keeper_name: String = "Volt Fox (Placeholder)"
@export var max_hp: float = 100.0
@export var move_speed: float = 2.6
@export var aggro_range: float = 10.0
@export var stop_distance: float = 2.2

var current_hp: float = 100.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var hit_flash_timer: float = 0.0
var knockback_velocity: Vector3 = Vector3.ZERO
var is_defeated: bool = false
var player_ref: Node3D = null

@onready var body_mesh: MeshInstance3D = $BodyMesh
@onready var collision_shape: CollisionShape3D = $CollisionShape3D

var _base_material: StandardMaterial3D = null
var _flash_material: StandardMaterial3D = null

func _ready() -> void:
	add_to_group("keepers")
	current_hp = max_hp
	if body_mesh and body_mesh.get_surface_override_material(0) is StandardMaterial3D:
		_base_material = body_mesh.get_surface_override_material(0)
	_flash_material = StandardMaterial3D.new()
	_flash_material.albedo_color = Color(1.0, 0.92, 0.85, 1.0)
	_flash_material.emission_enabled = true
	_flash_material.emission = Color(1.0, 0.35, 0.25, 1.0)
	_flash_material.emission_energy_multiplier = 1.8

	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player_ref = players[0]

	health_changed.emit(current_hp, max_hp)

func take_damage(amount: float, knockback_dir: Vector3 = Vector3.ZERO) -> void:
	if is_defeated:
		return
	current_hp = max(0.0, current_hp - amount)
	hit_flash_timer = 0.14
	if body_mesh and _flash_material:
		body_mesh.set_surface_override_material(0, _flash_material)
	if knockback_dir.length() > 0.01:
		knockback_velocity = knockback_dir.normalized() * 6.5

	health_changed.emit(current_hp, max_hp)

	if current_hp <= 0.0:
		_handle_defeat()

func _handle_defeat() -> void:
	is_defeated = true
	defeated.emit()
	if collision_shape:
		collision_shape.disabled = true
	if body_mesh:
		body_mesh.visible = false

func _physics_process(delta: float) -> void:
	if is_defeated:
		return

	if not is_on_floor():
		velocity.y -= gravity * delta

	if hit_flash_timer > 0.0:
		hit_flash_timer -= delta
		if hit_flash_timer <= 0.0 and body_mesh and _base_material:
			body_mesh.set_surface_override_material(0, _base_material)

	# Decay knockback
	knockback_velocity = knockback_velocity.move_toward(Vector3.ZERO, 18.0 * delta)

	# Simple placeholder chase behavior
	var chase_vel = Vector3.ZERO
	if player_ref and is_instance_valid(player_ref):
		var to_player = player_ref.global_position - global_position
		to_player.y = 0.0
		var dist = to_player.length()
		if dist > stop_distance and dist < aggro_range:
			var dir = to_player.normalized()
			chase_vel = dir * move_speed
			rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), 6.0 * delta)

	velocity.x = chase_vel.x + knockback_velocity.x
	velocity.z = chase_vel.z + knockback_velocity.z
	move_and_slide()
