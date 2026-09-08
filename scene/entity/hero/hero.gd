class_name Hero extends TextureRect

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D

var _tween: Tween # 主要用于移动的补间

func _ready() -> void:
	LevelManager.hero = self
	LevelBus.true_end.connect(_stage_begin)
	LevelBus.true_stage_change.connect(_stage_next)

func _stage_begin() -> void:
	anima.play_backwards("win_put_hand")
 
# 举手
func _stage_next(value: int) -> void:
	match value:
		1: anima.play("win")
		2: anima.play("win_begin_haha")
		3: anima.play("win_end")

# 移动
func _input(event: InputEvent) -> void:
	if LevelManager._can_hero_action(): # 需要先判定玩家是否可以移动
		if event is InputEventKey:
			# 此后四个方向需要进一步在地图部分进行判定 但是左右按键不论情况一定会修改玩家纹理方向
			if event.is_action_pressed("ui_up"):
				_try_move(Vector2(0, -1))
			elif event.is_action_pressed("ui_down"):
				_try_move(Vector2(0, 1))
			elif event.is_action_pressed("ui_left"):
				_try_move(Vector2(-1, 0))
			elif event.is_action_pressed("ui_right"):
				_try_move(Vector2(1, 0))

# 尝试移动
func _try_move(dir: Vector2) -> void:
	if TweenHelper.is_valid(_tween): # 上次移动没结束就不接收本次输入
		return
	# 转向不受移动影响
	if dir.x == -1:
		anima.flip_h = true
	else:
		anima.flip_h = false
	# 移动判定
	if LevelManager.game_map._try_move(position, dir): # 传过去判定是否能移动
		pass
	else:
		pass
