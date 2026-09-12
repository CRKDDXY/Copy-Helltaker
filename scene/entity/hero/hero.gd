class_name Hero extends TextureRect

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D

var _tween: Tween # 主要用于移动的补间
var _blood_tween: Tween # 角色闪红补间 不用之前的统一补间 保持之前调好的手感

func _ready() -> void:
	LevelManager.hero = self
	
	LevelBus.true_end.connect(_stage_begin)
	LevelBus.true_stage_change.connect(_stage_next)
	
	anima.animation_finished.connect(_anima_finished)

# 胜利动画部分
func _stage_begin() -> void: # 放手
	LevelManager._set_to_next() # 设置状态
	anima.play_backwards("win_put_hand")
func _stage_next(value: int) -> void: # 举手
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
	if LevelManager.will_die: # 已经抵达极限位置了 直接传1过去扣一步触发死亡
		LevelBus.step_change.emit(1)
		return
	if TweenHelper.is_valid(_tween): # 上次移动没结束就不接收本次输入
		return
	# 转向不受移动影响
	if dir.x != 0:
		anima.flip_h = dir.x < 0
	# 移动判定
	var goal_pos_entity: Array = LevelHelper._try_move(position, dir)  # 传过去获取目标位置上的对象们
	_tween = TweenHelper.reset(self, _tween) # 初始统一补间
	var cost: int = 0 # 调用的步数
	var is_actioned: bool = false
	 # 可以移动的情况 除了空地还有就是只有地刺的格子
	if goal_pos_entity.size() == 0 or (goal_pos_entity.size() == 1 and LevelHelper._has_type(goal_pos_entity, Caltrop)):
		cost = 1
		is_actioned = true
		_anima_change("move") # 设置动画
		LevelHelper._vfx_add(position, LevelHelper.MOVE_BUBBLE) # 添加移动气泡
		# 移动部分
		_tween.tween_method(_entity_move.bind(self), position, position + dir * Vector2.ONE * 67, 0.08).set_ease(Tween.EASE_OUT_IN)
		# 对应的更改自身在地图表中的位置 此处装在回调内是因为更新是依靠坐标来的 所以得等到移动到位后才能继续移动
		_tween.tween_callback(
			func():
				LevelHelper._updata_map(self)
				LevelBus.judge_success.emit() # 判定位置在移动结束后
		)
	else:
		# 骷髅和石头互斥 不会同时在一个格子上
		var sk: Sk = LevelHelper._has_type(goal_pos_entity, Sk) # 是否有骷髅
		var box: Box = LevelHelper._has_type(goal_pos_entity, Box) # 是否有石头
		if sk != null:
			cost = 1
			is_actioned = true
			_anima_change("kick")
			if sk._is_live(sk.position, dir): # 把目标位置传过去 再加方向
				_tween.tween_method(_entity_move.bind(sk), sk.position, sk.position + dir * Vector2.ONE * 67, 0.08).set_ease(Tween.EASE_OUT_IN)
				_tween.tween_callback(func(): LevelHelper._updata_map(sk)) # 没死亡才更新位置
				sk._get_hurt(dir) # 传递收击方向
			else:
				# 骷髅死亡
				sk._get_die()
				_tween.tween_callback(func(): LevelHelper._delete_map(sk)) # 如果是死亡那么删除表中对象位置
		elif box != null: # 石头应该是没有被提烂的情况 只有移动和摇晃
			cost = 1
			is_actioned = true
			_anima_change("kick")
			if box._can_move(box.position, dir):
				_tween.tween_method(_entity_move.bind(box), box.position, box.position + dir * Vector2.ONE * 67, 0.08).set_ease(Tween.EASE_OUT_IN)
				_tween.tween_callback( # 踹移动了
					func():
						LevelHelper._updata_map(box)
						box._save_base_pos() # 重新记录位置
				)
				box._move()
			else:
				box._shake()
				TweenHelper.kill(_tween)
		else:
			TweenHelper.kill(_tween)
	# 判定玩家结束后脚下是否是地刺
	if TweenHelper.is_valid(_tween):
		await _tween.finished
	var is_hurt: bool = LevelHelper._stand_on_caltrop(self) # 这里只是判定了位置 但是没有判定是否移动过
	if is_hurt and is_actioned:
		cost = 2
		LevelBus.true_end_shake.emit() # 震动部分
		_get_hurt()
	# 扣除步数
	LevelBus.step_change.emit(cost) # 需要传递消耗的步数

# 对象移动
func _entity_move(value: Vector2, entity: Node) -> void:
	entity.position = value

# 动画控制
func _anima_change(anima_name: String) -> void:
	anima.stop() # 先重置 避免两段位移用同一个移动动画
	anima.play(anima_name)
func _anima_finished() -> void:
	if ["move", "kick"].find(anima.animation) != -1: # 不存在的时候返回-1
		anima.play("idle")
# 角色颜色闪红 + 血液动画
func _get_hurt() -> void:
	LevelHelper._vfx_add(position, LevelHelper.HERO_HURT)
	_blood_tween = TweenHelper.reset(self, _tween)
	_blood_tween.tween_property(anima, "modulate", Color(1.0, 0.0, 0.0, 1.0), 0.1)
	_blood_tween.tween_property(anima, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.1)
