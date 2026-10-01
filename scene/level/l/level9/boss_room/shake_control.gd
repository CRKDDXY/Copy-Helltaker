class_name ShakeControl extends Node

# 震动控制器
# 踩到地刺过后会震动的部分 此部分代码与死亡界面复用

@export var controlled_node: Node # 受控制节点

@warning_ignore_start("UNUSED_SIGNAL")
signal into_shake()
signal out_shake()

# 震动参数
@export var shake_intensity: Vector2 = Vector2.ONE  # 震动强度（像素）
@export var _is_shaking: bool = false

# 总共震动的帧数 -> 这种是踩到地刺了或者收录动画的震动
var total_shake_delta: int = 0
const HEART: int = 60 # 受伤的时候 会震动的帧数

# 频率
@export var update_interval: int = 2  # 每2帧更新一次位置
var _frame_count: int = 0

func _ready() -> void:
	LevelBus.true_end_shake.connect(func(): total_shake_delta = HEART) # 震动
	# 玩家死亡的屏幕震动
	LevelBus.hero_died.connect(func(_h: Vector2): _hero_died())
	LevelBus.hero_died_no_pos.connect(_hero_died)

# 玩家死亡的屏幕震动
func _hero_died() -> void:
	shake_intensity = Vector2(4, 2) # 震动强度比踩到地刺强烈
	_is_shaking = true

func _process(_delta: float) -> void:
	if _is_shaking == false and total_shake_delta <= 0:
		return
	if _is_shaking == false:
		total_shake_delta -= 1
		if total_shake_delta <= 0:
			controlled_node.position = Vector2.ZERO  # 恢复固定位置 - 保证震动结束的时候会归位
	# 频率控制
	_frame_count += 1
	if _frame_count % update_interval != 0:
		return
	# 生成随机偏移
	var offset = Vector2(
		round(randf_range(-1.0, 1.0) * shake_intensity.x),
		round(randf_range(-1.0, 1.0) * shake_intensity.y)
	)
	controlled_node.position = offset
