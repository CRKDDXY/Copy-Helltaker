class_name Hero extends TextureRect

# hero脚本 + 移动处理器
# 本质移动操作处理器 hero并没有多少个体的东西

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D

var _tween: Tween # 主要用于移动的补间
var _blood_tween: Tween # 角色闪红补间 不用之前的统一补间 保持之前调好的手感

var this_turn_set: bool = false
var cost: int = 0: # 本次移动调用的步数
	set(value):
		cost = value
		if this_turn_set == false: # 每次行动只能传一次有效信号出去
			return
		this_turn_set = false
		if cost != 0: # 添加此信号过后需要控制每次的设置次数
			LevelBus.confirm_step.emit() # 有效移动时候的信号

var invincible: bool = false # 是否处于上帝模式

func _ready() -> void:
	
	LevelManager.hero = self
	LevelManager.base_hero_pos = position
	LevelManager.have_key = false
	
	LevelBus.hero_already.emit()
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
	var should_try_thrid: bool = false # 是否还要继续进行处理
	_tween = TweenHelper.reset(self, _tween) # 初始统一补间
	cost = 0 # 重置步数
	this_turn_set = true # 重置校验变量
	 # 可以移动的情况 除了空地还有就是只有地刺的格子
	if goal_pos_entity.size() == 0:
		_easy_move(dir) # 空白的直接尝试移动就行了
	elif goal_pos_entity.size() == 1:
		should_try_thrid = _try_again_move(goal_pos_entity, dir) # 目标格子单位不为空 再次尝试移动
	if should_try_thrid or goal_pos_entity.size() >= 2: # 涉及hero踢东西的情况
		_other_action_tyep(goal_pos_entity, dir)
	# 收尾部分
	if cost != 0:
		if TweenHelper.is_valid(_tween):
			await _tween.finished
		if LevelHelper._stand_on_caltrop(self): # 判定是否站在了此地刺上面 会有额外扣步数和特效
			cost = 2
			LevelBus.true_end_shake.emit() # 震动部分
			_get_hurt(Caltrop)
	else:
		TweenHelper.kill(_tween)
	# 最后扣除步数
	LevelBus.step_change.emit(cost) # 需要传递消耗的步数
	LevelBus.moved_pos.emit(LevelHelper._get_map_loacl(self)) # 移动后的最终位置

# 动画控制
func _anima_change(anima_name: String) -> void:
	anima.stop() # 先重置 避免两段位移用同一个移动动画
	anima.play(anima_name)
func _anima_finished() -> void:
	if ["move", "kick"].find(anima.animation) != -1: # 不存在的时候返回-1
		anima.play("idle")

# 角色颜色闪红 + 血液动画
# 传递攻击者类型
func _get_hurt(attacker: Variant = null) -> void:
	LevelBus.hero_get_hurt.emit(attacker) # 角色受伤信号
	LevelHelper._vfx_add(position, LevelHelper.HERO_HURT)
	_blood_tween = TweenHelper.reset(self, _blood_tween)
	_blood_tween.tween_property(anima, "modulate", Color(1.0, 0.0, 0.0, 1.0), 0.1)
	_blood_tween.tween_property(anima, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.1)

# 角色移动部分
# 正常向空白格子移动
func _easy_move(dir: Vector2) -> void:
	
	# 特殊关卡处理 第九关的BOSS房地板是移动的
	if LevelManager.level_index == 9 and LevelManager.child_level_index != 0:
		# 左右限位
		var now_pos: Vector2i = LevelHelper._get_map_loacl(self)
		if now_pos.x == 11 and dir.x == 1:
			LevelBus.hit_chain_angle.emit(now_pos, dir)
			return
		if now_pos.x == 5 and dir.x == -1:
			LevelBus.hit_chain_angle.emit(now_pos, dir)
			return
	
	cost = 1
	_anima_change("move") # 设置动画
	LevelHelper._vfx_add(position, LevelHelper.MOVE_BUBBLE) # 添加移动气泡
	# 移动部分
	LevelBus.hero_moving.emit(dir)
	
	# 外部调用移动
	if TweenHelper.is_valid(_tween) == false:
		_tween = TweenHelper.reset(self, _tween)
	
	_tween.tween_method(LevelHelper._entity_move.bind(self), position, position + dir * Vector2.ONE * 67, 0.08).set_ease(Tween.EASE_OUT_IN)
	# 对应的更改自身在地图表中的位置 此处装在回调内是因为更新是依靠坐标来的 所以得等到移动到位后才能继续移动
	_tween.tween_callback(
		func():
			LevelHelper._updata_map(self) # 更新自己双表中的位置
			LevelBus.judge_success.emit() # 判定位置在移动结束后
	)

# 再次尝试移动 此方法传来的entitys大小必为1
func _try_again_move(entitys: Array, dir: Vector2) -> bool:
	if LevelHelper._has_type(entitys, Caltrop): # 地刺
		_easy_move(dir)
	elif LevelHelper._has_type(entitys, ChainAttack):
		_easy_move(dir)
	elif LevelHelper._has_type(entitys, Key): # 钥匙
		_easy_move(dir)
		LevelManager.have_key = true
		LevelHelper._vfx_add(position + dir * Vector2.ONE * 67, LevelHelper.KEY) # 在key的脚下放效果
		_tween.tween_callback(func(): LevelHelper._delete_map(entitys[0]))
	elif LevelHelper._has_type(entitys, Door): # 门 -> 门虽然是继承的box 但是这里不传递出去了 否者玩家移动得解耦成信号 看后续是否有必要再考虑改
		if LevelManager.have_key:
			_tween.tween_callback(func(): LevelHelper._delete_map(entitys[0])) # 清除
			_easy_move(dir) # 移动
			LevelHelper._vfx_add(position + dir * Vector2.ONE * 67, LevelHelper.KEY) # 在key的脚下放效果
			return false
	elif LevelHelper._has_type(entitys, EasterEgg): # 拾取了彩蛋
		_easy_move(dir)
		var puzzle: EasterEgg = entitys[0]
		match puzzle.type: # 触发彩蛋对话
			0: CcBus.help_bus.emit(LevelHelper.EASTER_EGG_CCDATA_1)
			1: CcBus.help_bus.emit(LevelHelper.EASTER_EGG_CCDATA_2)
			2: CcBus.help_bus.emit(LevelHelper.EASTER_EGG_CCDATA_3)
		LevelBus.easter_egg_find.emit(puzzle.type)
		LevelManager.help.puzzle = puzzle.type # 后续后释放一个信号 用来表示结束了 同时调用结束
		_tween.tween_callback(func(): LevelHelper._delete_map(puzzle))
	return true

# 其他情况部分 踢某个对象
func _to_handle(obstacle: Obstacle, dir: Vector2) -> void:
	cost = 1
	_anima_change("kick")
	obstacle._handle(dir, _tween) # 对应的传递给对象自身去处理

# 目标点位不只一个对象
func _other_action_tyep(entitys: Array, dir: Vector2) -> void:
	
	# 补丁 -> 末尾双地刺的情况
	if LevelManager.level_index == 9:
		if entitys.size() == 2:
			var number: int = 0
			for entity in entitys:
				if entity is Caltrop:
					number += 1
			if number == 2:
				_easy_move(dir)
				return
	
	for entity in entitys:
		if entity is EasterEgg:
			continue
		if entity is Obstacle: # 面对的是某个具体的障碍物
			_to_handle(entity, dir)
			break
