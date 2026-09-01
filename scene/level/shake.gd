extends Control

# 踩到地刺过后会震动的部分 此部分代码与死亡界面复用

@warning_ignore_start("UNUSED_SIGNAL")
signal into_shake()
signal out_shake()

# 震动参数
@export var shake_intensity: Vector2 = Vector2.ONE  # 震动强度（像素）
@export var _is_shaking: bool = false

# 总共震动的帧数
var total_shake_delta: int = 0

# 频率
@export var update_interval: int = 2  # 每2帧更新一次位置
var _frame_count: int = 0

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_action_pressed("ui_accept"):
			total_shake_delta = 60

func _shake() -> void:
	_is_shaking = true

func _process(_delta: float) -> void:
	if _is_shaking == false and total_shake_delta <= 0:
		return
	if _is_shaking == false:
		total_shake_delta -= 1
		if total_shake_delta <= 0:
			stop_shake()
	# 频率控制
	_frame_count += 1
	if _frame_count % update_interval != 0:
		return
	# 生成随机偏移
	var offset = Vector2(
		round(randf_range(-1.0, 1.0) * shake_intensity.x),
		round(randf_range(-1.0, 1.0) * shake_intensity.y)
	)
	position = offset

func stop_shake() -> void:
	_is_shaking = false
	position = Vector2.ZERO  # 恢复固定位置
