class_name Hero extends TextureRect

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D

var _tween: Tween # 主要用于移动的补间

const MOVE_BUBBLE: PackedScene = preload("res://scene/level/decoration/move_bubble/move_bubble.tscn") # 移动气泡

func _ready() -> void:
	LevelManager.hero = self
	LevelBus.true_end.connect(_stage_begin)
	LevelBus.true_stage_change.connect(_stage_next)
	
	anima.animation_finished.connect(_anima_finished)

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
	elif dir.x == 1:
		anima.flip_h = false
	# 移动判定
	if LevelManager.game_map._try_move(position, dir): # 传过去判定是否能移动
		# 可通行
		anima.play("move")
		# 气泡
		var move_bubble: MoveBubble = MOVE_BUBBLE.instantiate()
		get_parent().add_child(move_bubble)
		move_bubble.position = position # 旧位置
		move_bubble._start() # 播放气泡
		_tween = TweenHelper.reset(self, _tween)
		_tween.tween_property(self, "position", position + dir * Vector2.ONE * 67, 0.1).set_ease(Tween.EASE_OUT)
		# 对应的更改自身在地图表中的位置 此处装在回调内是因为更新是依靠坐标来的 所以得等到移动到位后才能继续移动
		_tween.tween_callback(func(): LevelManager.game_map._entity_map_change(self))
		_tween.tween_interval(0.05) # 操作死区
	# else: 有障碍物的情况 不做处理

func _anima_finished() -> void:
	if anima.animation == "move":
		anima.play("idle")
