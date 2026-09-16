class_name Caltrop extends TextureRect

# 地刺

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D

var type: int = 0 # 枚举状态
var _is_working: bool = true # 地刺凹凸状态

func _ready() -> void:
	anima.frame_changed.connect(_anima_frame_changed)

func _set_type(t: int) -> void:
	type = t
	if type == 1:
		LevelBus.confirm_step.connect(_type_1_change)
	elif type == 2:
		LevelBus.confirm_step.connect(_type_1_change)
		_is_working = false
		_fase_set_anima()

# 玩家移动
func _type_1_change() -> void:
	_is_working = !_is_working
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
	if type == 0 or _is_working == false:
		return
	if anima.animation == "show" and anima.frame == 2:
		var _on_me: Array = LevelHelper._try_move(position, Vector2i.ZERO) # 获取身上的单位
		for entity: Node in _on_me:
			if entity is Sk:
				LevelHelper._delete_map(entity)
				entity._get_die()
				return
