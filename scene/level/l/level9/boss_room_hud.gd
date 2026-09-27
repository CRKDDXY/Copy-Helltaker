extends Control

# 本体BOSS战斗 HUD演绎部分

# 大背景板
@onready var background: Control = %Background

# 左右下角齿轮
@onready var sin_gears_left: AnimatedSprite2D = %SinGearsLeft
@onready var sin_gears_right: AnimatedSprite2D = %SinGearsRight


@export var back_speed: float = 100 # 背景板的移动速度

var back_move: bool = false
var back_px: float = 0 # 背景板已经移动过的距离

# 公用补间
var _tween: Tween

func _ready() -> void:
	# 初始设置齿轮不播放
	sin_gears_left.speed_scale = 0.0
	sin_gears_right.speed_scale = 0.0

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_action_pressed("ui_accept"):
			_start()
			_background_state_change()

# 启动
func _start() -> void:
	_tween = TweenHelper.reset(self, _tween)
	# 齿轮启动部分
	_tween.tween_method(_sin_gears_fps_change, 0.0, 0.4, 1)
	_tween.parallel().tween_callback(func(): _sin_gears_fps_change(1.0)).set_delay(1)

# 齿轮动画转速设置
func _sin_gears_fps_change(value: float) -> void:
	sin_gears_left.speed_scale = value
	sin_gears_right.speed_scale = value

# 背景移动部分
func _background_state_change() -> void:
	back_move = !back_move

# 背景板移动部分
func _process(delta: float) -> void:
	if back_move:
		background.position.y -= back_speed * delta # 背景板移动
		back_px += back_speed * delta # 距离变化
		if back_px >= 656 * 0.65:
			background.position.y = 0 # 重置
			back_px = 0.0
