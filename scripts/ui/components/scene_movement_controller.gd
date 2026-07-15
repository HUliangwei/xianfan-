class_name SceneMovementController
extends RefCounted

## 统一场景移动和时间控制器
## 适用于酒馆、大地图等需要 WASD/鼠标移动且自动管理时间流逝的场景

signal movement_started
signal movement_stopped

var _parent_control: Control
var _player_marker: Control
var _target_position: Vector2
var _speed: float = 200.0
var _collision_rects: Array = []
var _actor_size: Vector2 = Vector2(76, 104)
var _collision_size: Vector2 = Vector2(24, 18)
var _bounds_min: Vector2 = Vector2.ZERO
var _bounds_max: Vector2 = Vector2(1180, 680)
var _wasd_active: bool = false
var _time_should_run: bool = true
var _step_sound_callback: Callable
var _step_interval: float = 0.26
var _step_accumulator: float = 0.0

func setup(parent: Control, player_marker: Control, speed: float, bounds_min: Vector2, bounds_max: Vector2):
	_parent_control = parent
	_player_marker = player_marker
	_speed = speed
	_bounds_min = bounds_min
	_bounds_max = bounds_max
	if player_marker != null:
		_target_position = player_marker.position

func set_collision_params(actor_size: Vector2, collision_size: Vector2):
	_actor_size = actor_size
	_collision_size = collision_size

func set_collision_rects(rects: Array):
	_collision_rects = rects

func set_step_sound_callback(callback: Callable, interval: float = 0.26):
	_step_sound_callback = callback
	_step_interval = interval

func get_target_position() -> Vector2:
	return _target_position

func set_target_position(pos: Vector2):
	_target_position = clamp_position(pos)

func clamp_position(pos: Vector2) -> Vector2:
	var x = clamp(float(pos.x), _bounds_min.x, _bounds_max.x)
	var y = clamp(float(pos.y), _bounds_min.y, _bounds_max.y)
	return Vector2(x, y)

func handle_mouse_click(local_pos: Vector2) -> bool:
	## 处理鼠标点击移动，返回是否处理了输入
	_target_position = clamp_position(local_pos)
	_wasd_active = false
	_ensure_time_running()
	movement_started.emit()
	return true

func handle_wasd_input(delta: float) -> bool:
	## 处理WASD键盘输入，返回是否正在移动
	var direction = Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		direction.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		direction.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		direction.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		direction.x += 1.0
	
	if direction == Vector2.ZERO:
		if _wasd_active:
			_wasd_active = false
			movement_stopped.emit()
		return false
	
	if not _wasd_active:
		_wasd_active = true
		movement_started.emit()
	
	var step = direction.normalized() * _speed * delta * 2.0
	_target_position = clamp_position(_player_marker.position + step)
	_ensure_time_running()
	return true

func update_movement(delta: float) -> Dictionary:
	## 更新移动，返回移动结果字典 { moved: bool, position: Vector2, reached: bool }
	if _player_marker == null:
		return { "moved": false, "position": Vector2.ZERO, "reached": false }
	
	var old_pos = _player_marker.position
	var new_pos = _move_with_collision(old_pos, _target_position, _speed * delta)
	_player_marker.position = new_pos
	
	var moved = new_pos.distance_to(old_pos) > 0.1
	var reached = new_pos.distance_to(_target_position) < 4.0
	
	if moved and _step_sound_callback.is_valid():
		_step_accumulator += delta
		if _step_accumulator >= _step_interval:
			_step_accumulator = 0.0
			_step_sound_callback.call()
	
	if reached and _wasd_active:
		# WASD模式下到达目标后停止（持续按键会在下一帧重新设置目标）
		pass
	
	return { "moved": moved, "position": new_pos, "reached": reached }

func _move_with_collision(from_pos: Vector2, to_pos: Vector2, distance: float) -> Vector2:
	var next_pos = from_pos.move_toward(to_pos, distance)
	next_pos = clamp_position(next_pos)
	var actor_rect = _actor_collision_rect(next_pos)
	for rect in _collision_rects:
		if actor_rect.intersects(rect):
			return from_pos
	return next_pos

func _actor_collision_rect(position: Vector2) -> Rect2:
	return Rect2(
		position + Vector2((_actor_size.x - _collision_size.x) * 0.5, _actor_size.y - _collision_size.y - 4.0),
		_collision_size
	)

func _ensure_time_running():
	if _time_should_run and World.is_paused():
		World.set_paused(false)

func set_time_should_run(should_run: bool):
	_time_should_run = should_run

func is_moving() -> bool:
	return _wasd_active or (_player_marker != null and _player_marker.position.distance_to(_target_position) > 4.0)

func stop_movement():
	_wasd_active = false
	if _player_marker != null:
		_target_position = _player_marker.position
	movement_stopped.emit()
