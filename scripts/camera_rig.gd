extends Node3D

@export var target_path: NodePath
@export var follow_speed: float = 10.0
@export var sensitivity: float = 0.006
@export var min_pitch: float = -0.75
@export var max_pitch: float = 0.45

var target: Node3D = null
var pitch: float = -0.25
var _drag_touch_index: int = -1

@onready var spring_arm: SpringArm3D = $SpringArm3D

func _ready() -> void:
	if target_path != NodePath():
		target = get_node_or_null(target_path)
	if spring_arm:
		spring_arm.rotation.x = pitch

func _process(delta: float) -> void:
	if target == null:
		return
	var desired_pos = target.global_position + Vector3(0.0, 1.5, 0.0)
	global_position = global_position.lerp(desired_pos, follow_speed * delta)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var screen_w = get_viewport().get_visible_rect().size.x
		# Only drag camera on right half of the screen so left thumb owns the joystick
		if event.pressed and event.position.x > screen_w * 0.45 and _drag_touch_index == -1:
			_drag_touch_index = event.index
		elif not event.pressed and event.index == _drag_touch_index:
			_drag_touch_index = -1
	elif event is InputEventScreenDrag and event.index == _drag_touch_index:
		rotation.y -= event.relative.x * sensitivity
		pitch = clamp(pitch - event.relative.y * sensitivity, min_pitch, max_pitch)
		if spring_arm:
			spring_arm.rotation.x = pitch
