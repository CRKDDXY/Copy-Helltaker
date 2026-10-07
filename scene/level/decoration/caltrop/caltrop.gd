class_name Caltrop extends TextureRect

# 地刺

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D

var type: int = 0 # 枚举状态
var _is_working: bool = true # 地刺凹凸状态

func _ready() -> void:
	LevelBus.delta_judge.connect(_delta_judge)
	anima.frame_changed.connect(_anima_frame_changed)

# 帧检测 判定玩家某帧是否在地刺上
func _delta_judge(hero_pos: Vector2i) -> void:
	# print(hero_pos)
	if _is_working and LevelHelper._get_map_loacl(self) == hero_pos:
		LevelBus.hero_died_no_pos.emit()

func _set_type(t: int) -> void:
	type = t
	if type == 1:
		LevelBus.confirm_step.connect(_type_1_change)
	elif type == 2:
		LevelBus.confirm_step.connect(_type_1_change)
		_is_working = false
		_fase_set_anima()
	elif type == 3: # 第九关特用
		_anima_change()
		_is_working = false
		await get_tree().create_timer(1, false).timeout # 地刺存在时间是固定的
		_type_3_change() # -> _anima_frame_changed()

# 玩家移动 -> 推箱子关卡随行动当帧变化
func _type_1_change() -> void:
	_is_working = !_is_working
	_anima_change()

# 第九关上下两排地刺 -> 即时移动 随动画+帧数变化
func _type_3_change() -> void:
	_is_working = false
	_anima_change()

func _anima_change() -> void:
	anima.stop()
	if _is_working:
		anima.play("show")
	else:
		anima.play("hide")

# 快速设置状态而不是等待自然播放
func _fase_set_anima() -> void:
	match type:
		2: 
			anima.animation = "hide"
			anima.frame = 4

# 动画播放结束
func _anima_frame_changed() -> void:
	if type == 3:
		_for_levle_nine()
		return
	if type == 0 or _is_working == false:
		return
	if anima.animation == "show" and anima.frame == 2:
		var _on_me: Array = LevelHelper._try_move(position, Vector2i.ZERO) # 获取身上的单位
		for entity: Node in _on_me:
			if entity is Sk:
				LevelHelper._delete_map(entity)
				entity._get_die()
				return

# 第九关地刺的特定处理
func _for_levle_nine() -> void:
	if anima.animation == "hide":
		if anima.frame == 2:
			_is_working = false
		if anima.frame == 4:
			LevelHelper._delete_map(self) # 从地图中删除 - 其中带有queue
	elif anima.animation == "show" and anima.frame == 3:
		_is_working = true
