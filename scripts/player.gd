extends CharacterBody3D

@export var move_speed: float = 6.5
@export var dodge_speed: float = 15.0
@export var jump_velocity: float = 6.2
@export var rotation_speed: float = 10.0
@export var attack_damage: float = 25.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_rig: Node3D = null
var touch_move_vector: Vector2 = Vector2.ZERO

var is_dodging: bool = false
var dodge_timer: float = 0.0
var dodge_cooldown: float = 0.0
var dodge_direction: Vector3 = Vector3.ZERO

var is_attacking: bool = false
var attack_timer: float = 0.0
var attack_cooldown: float = 0.0
var hit_targets_this_swing: Array = []

@onready var model_root: Node3D = $ModelRoot
@onready var blade_pivot: Node3D = $ModelRoot/BladePivot
@onready var attack_hitbox: Area3D = $ModelRoot/AttackHitbox

func _ready() -> void:
	add_to_group("player")
	if has_node("../CameraRig"):
		camera_rig = get_node("../CameraRig")
	if attack_hitbox:
		attack_hitbox.monitoring = false
		attack_hitbox.body_entered.connect(_on_attack_hitbox_body_entered)

func set_touch_move(vec: Vector2) -> void:
	touch_move_vector = vec

func trigger_jump() -> void:
	if is_on_floor() and not is_dodging:
		velocity.y = jump_velocity

func trigger_dodge() -> void:
	if not is_dodging and dodge_cooldown <= 0.0:
		is_dodging = true
		dodge_timer = 0.22
		dodge_cooldown = 0.45
		var dir = _get_input_direction()
		if dir.length() > 0.1:
			dodge_direction = dir.normalized()
		else:
			dodge_direction = -model_root.global_transform.basis.z.normalized()

func trigger_attack() -> void:
	if not is_attacking and attack_cooldown <= 0.0 and not is_dodging:
		is_attacking = true
		attack_timer = 0.24
		attack_cooldown = 0.34
		hit_targets_this_swing.clear()
		if blade_pivot:
			blade_pivot.rotation.y = 1.45
		if attack_hitbox:
			attack_hitbox.monitoring = true

func _on_attack_hitbox_body_entered(body: Node3D) -> void:
	if not is_attacking:
		return
	if body == self or body in hit_targets_this_swing:
		return
	if body.has_method("take_damage"):
		hit_targets_this_swing.append(body)
		var knockback_dir = (body.global_position - global_position)
		knockback_dir.y = 0.0
		if knockback_dir.length() > 0.01:
			knockback_dir = knockback_dir.normalized()
		else:
			knockback_dir = -model_root.global_transform.basis.z.normalized()
		body.take_damage(attack_damage, knockback_dir)

func _get_input_direction() -> Vector3:
	var input_vec = touch_move_vector
	if input_vec.length() < 0.05:
		var kb_x = Input.get_axis("ui_left", "ui_right")
		var kb_y = Input.get_axis("ui_up", "ui_down")
		input_vec = Vector2(kb_x, kb_y)

	if input_vec.length() < 0.05:
		return Vector3.ZERO

	var cam_yaw: float = 0.0
	if camera_rig != null:
		cam_yaw = camera_rig.rotation.y

	var forward = Vector3(-sin(cam_yaw), 0.0, -cos(cam_yaw))
	var right = Vector3(cos(cam_yaw), 0.0, -sin(cam_yaw))
	return (right * input_vec.x + forward * (-input_vec.y)).normalized()

func _physics_process(delta: float) -> void:
	# Cooldowns
	if dodge_cooldown > 0.0:
		dodge_cooldown -= delta
	if attack_cooldown > 0.0:
		attack_cooldown -= delta

	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Attack state and hitbox window
	if is_attacking:
		attack_timer -= delta
		if blade_pivot:
			blade_pivot.rotation.y = lerp_angle(blade_pivot.rotation.y, -1.2, 16.0 * delta)
		if attack_timer <= 0.0:
			is_attacking = false
			if attack_hitbox:
				attack_hitbox.monitoring = false
	elif blade_pivot:
		blade_pivot.rotation.y = lerp_angle(blade_pivot.rotation.y, 0.0, 10.0 * delta)

	# Movement / Dodge
	if is_dodging:
		dodge_timer -= delta
		velocity.x = dodge_direction.x * dodge_speed
		velocity.z = dodge_direction.z * dodge_speed
		if dodge_timer <= 0.0:
			is_dodging = false
	else:
		var dir = _get_input_direction()
		if dir.length() > 0.05:
			var speed_mult = 0.45 if is_attacking else 1.0
			velocity.x = dir.x * move_speed * speed_mult
			velocity.z = dir.z * move_speed * speed_mult
			var target_angle = atan2(-dir.x, -dir.z)
			model_root.rotation.y = lerp_angle(model_root.rotation.y, target_angle, rotation_speed * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, move_speed * 8.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, move_speed * 8.0 * delta)

	move_and_slide()
