class_name Box extends Obstacle

@export var box_type: Array[Texture] # 贴图

# 震动参数
var shake_intensity: Vector2 = Vector2(2, 2)  # 震动强度（像素）
var total_shake_delta: int = 0 # 总共震动帧数
var update_interval: int = 10 # 每2帧更新一次位置
var _frame_count: int = 0 # 计数器
var base_pos: Vector2 # 用于复位的位置

var type: int = 0:
	set(value):
		if value > 0 and value < box_type.size():
			texture = box_type[value]

# 记录初始震动位置用于复位
func _ready() -> void:
	_save_base_pos.call_deferred()
func _save_base_pos() -> void:
	base_pos = position # 默认位置

# 判定本次移动过后是否还存活 也就是是否被踢到墙上了
func _can_move(pos: Vector2, dir: Vector2i) -> bool:
	var entitys: Array = LevelHelper._try_move(pos, dir)
	if entitys.size() == 0:
		return true
	elif entitys.size() == 1 and (LevelHelper._has_type(entitys, Caltrop) or LevelHelper._has_type(entitys, Key)): # 也可以往地刺上推
		return true
	return false

# 被踹移动了
func _move() -> void:
	LevelHelper._vfx_add(position, LevelHelper.SK_HURT) # 受击效果

# 硬踹震动
func _shake() -> void:
	LevelHelper._vfx_add(position + Vector2(randi_range(-5, 5), randi_range(-5, 5)), LevelHelper.SMALL_HURT) # 受击效果
	position = base_pos # 默认位置
	total_shake_delta = 31

# 晃动
func _process(_delta: float) -> void:
	if total_shake_delta <= 0:
		return
	total_shake_delta -= 1
	if total_shake_delta <= 0:
		position = base_pos  # 恢复固定位置 - 保证震动结束的时候会归位
		return
	# 频率控制
	_frame_count += 1
	if _frame_count % update_interval != 0:
		return
	# 生成随机偏移
	var offset = Vector2(
		round(MathHelper.randf_no_middle(-1.0, 1.0, -0.5, 0.5) * shake_intensity.x),
		round(MathHelper.randf_no_middle(-1.0, 1.0, -0.5, 0.5) * shake_intensity.y)
	)
	position = base_pos + offset

func _handle(dir: Vector2, _tween: Tween) -> void:
	if _can_move(position, dir):
		_tween.tween_method(LevelHelper._entity_move.bind(self), position, position + dir * Vector2.ONE * 67, 0.08).set_ease(Tween.EASE_OUT_IN)
		_tween.tween_callback( # 踹移动了
			func():
				LevelHelper._updata_map(self)
				_save_base_pos() # 重新记录位置
		)
		_move()
	else:
		_tween.tween_callback(func(): pass)
		_shake() # 晃动 + vfx效果
