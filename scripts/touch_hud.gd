extends CanvasLayer

@export var player_path: NodePath
@export var keeper_path: NodePath

var player: Node = null
var keeper: Node = null
var _joystick_touch_index: int = -1
var _joystick_radius: float = 64.0
var _joystick_center: Vector2 = Vector2.ZERO

@onready var joystick_base: Control = $JoystickBase
@onready var joystick_knob: Control = $JoystickBase/Knob
@onready var btn_attack: Button = $ActionButtons/AttackBtn
@onready var btn_dodge: Button = $ActionButtons/DodgeBtn
@onready var btn_jump: Button = $ActionButtons/JumpBtn
@onready var fps_label: Label = $TopBar/FpsLabel
@onready var keeper_bar_box: Control = $TopBar/KeeperHealthBox
@onready var keeper_name_label: Label = $TopBar/KeeperHealthBox/KeeperNameLabel
@onready var keeper_hp_bar: ProgressBar = $TopBar/KeeperHealthBox/KeeperHPBar

func _ready() -> void:
	if player_path != NodePath():
		player = get_node_or_null(player_path)
	if keeper_path != NodePath():
		keeper = get_node_or_null(keeper_path)
		if keeper:
			if keeper_name_label and "keeper_name" in keeper:
				keeper_name_label.text = keeper.keeper_name
			if keeper.has_signal("health_changed"):
				keeper.health_changed.connect(_on_keeper_health_changed)
			if keeper.has_signal("defeated"):
				keeper.defeated.connect(_on_keeper_defeated)
			if "current_hp" in keeper and "max_hp" in keeper:
				_on_keeper_health_changed(keeper.current_hp, keeper.max_hp)

	if btn_attack:
		btn_attack.pressed.connect(func():
			if player and player.has_method("trigger_attack"):
				player.trigger_attack()
		)
	if btn_dodge:
		btn_dodge.pressed.connect(func():
			if player and player.has_method("trigger_dodge"):
				player.trigger_dodge()
		)
	if btn_jump:
		btn_jump.pressed.connect(func():
			if player and player.has_method("trigger_jump"):
				player.trigger_jump()
		)

func _on_keeper_health_changed(current_hp: float, max_hp: float) -> void:
	if keeper_hp_bar:
		keeper_hp_bar.max_value = max_hp
		keeper_hp_bar.value = current_hp

func _on_keeper_defeated() -> void:
	if keeper_name_label:
		keeper_name_label.text = "Keeper Defeated"

func _process(_delta: float) -> void:
	if fps_label:
		fps_label.text = "Last Sins | FPS: %d" % Engine.get_frames_per_second()

func _input(event: InputEvent) -> void:
	if joystick_base == null:
		return
	var base_rect = joystick_base.get_global_rect()
	_joystick_center = base_rect.position + base_rect.size * 0.5

	if event is InputEventScreenTouch:
		if event.pressed and base_rect.grow(40.0).has_point(event.position) and _joystick_touch_index == -1:
			_joystick_touch_index = event.index
			_update_joystick(event.position)
		elif not event.pressed and event.index == _joystick_touch_index:
			_joystick_touch_index = -1
			_reset_joystick()
	elif event is InputEventScreenDrag and event.index == _joystick_touch_index:
		_update_joystick(event.position)

func _update_joystick(touch_pos: Vector2) -> void:
	var offset = touch_pos - _joystick_center
	if offset.length() > _joystick_radius:
		offset = offset.normalized() * _joystick_radius
	if joystick_knob:
		joystick_knob.position = (joystick_base.size * 0.5) - (joystick_knob.size * 0.5) + offset
	if player and player.has_method("set_touch_move"):
		player.set_touch_move(offset / _joystick_radius)

func _reset_joystick() -> void:
	if joystick_knob:
		joystick_knob.position = (joystick_base.size * 0.5) - (joystick_knob.size * 0.5)
	if player and player.has_method("set_touch_move"):
		player.set_touch_move(Vector2.ZERO)
