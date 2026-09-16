class_name Sk extends Obstacle

# 骷髅怪

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D

var _is_on_caltrop: bool = false

func _ready() -> void:
	anima.animation_finished.connect(_anima_finished)

# 收击
func _get_hurt(dir: Vector2i) -> void:
	if dir.x == -1:
		anima.flip_h = false
	elif dir.x == 1:
		anima.flip_h = true
	anima.stop()
	anima.play("hurt")
	LevelHelper._vfx_add(position, LevelHelper.SK_HURT) # 受击效果
	LevelHelper._vfx_add(position, LevelHelper.MOVE_BUBBLE) # 地面气泡

# 死亡
func _get_die() -> void:
	anima.hide()
	LevelHelper._vfx_add(position, LevelHelper.SK_HURT) # 受击效果
	for i in range(randi_range(10, 14)):
		var wr: Wreckage = LevelHelper.WRECKAGE.instantiate()
		get_parent().add_child(wr)
		wr.global_position = anima.global_position - wr.size / 2 - Vector2(0, 10) # 神秘的硬编码
		wr._start() # 启动

func _anima_finished() -> void:
	if ["hurt"].find(anima.animation) != -1:
		anima.play("idle")

# 判定本次移动过后是否还存活 也就是是否被踢到墙上了
func _is_live(pos: Vector2, dir: Vector2i) -> bool:
	var entitys: Array = LevelHelper._try_move(pos, dir)
	if entitys.size() == 0: # 空白地块
		return true
	elif entitys.size() == 1 and LevelHelper._has_type(entitys, Caltrop): # 地刺地块
		var caltrop: Caltrop = entitys[0]
		if caltrop.type != 0: # 非常规类型
			_is_on_caltrop = caltrop._is_working
		else:
			_is_on_caltrop = true # 移动结束后落到了地刺或者会死亡的地块上 常规类型默认踩上去直接死亡
		return true
	return false # 其他情况/地块

# 骷髅兵的移动逻辑处理
func _handle(dir: Vector2, _tween: Tween) -> void:
	if _is_live(position, dir): # 把目标位置传过去 再加方向
		_tween.tween_method(LevelHelper._entity_move.bind(self), position, position + dir * Vector2.ONE * 67, 0.08).set_ease(Tween.EASE_OUT_IN) # 移动
		if _is_on_caltrop == false:
			_tween.tween_callback(func(): LevelHelper._updata_map(self)) # 没死亡才更新位置
			_get_hurt(dir) # 传递收击方向
		else:
			_get_hurt(dir) # 传递收击方向
			_tween.tween_callback(func():  # 回调中调用 移动结束才死亡
				LevelHelper._delete_map(self)
				_get_die()
			) # 如果是死亡那么删除表中对象位置
	else:
		_tween.tween_callback(func(): pass)
		_get_die() # 其他地块不能移动直接死就行了
		LevelHelper._delete_map(self) # 表中删除 + 自身释放
