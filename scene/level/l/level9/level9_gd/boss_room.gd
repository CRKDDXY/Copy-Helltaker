class_name BossRoom extends Control

# 本体BOSS战斗 HUD演绎部分
# 不同于之前推箱子的关卡 此即时行动部分需要额外的判定帧

# 大背景板
@onready var background: Control = %Background

# 左右下角齿轮
@onready var sin_gears_left: AnimatedSprite2D = %SinGearsLeft
@onready var sin_gears_right: AnimatedSprite2D = %SinGearsRight

# 左右上角的锁链滚筒
@onready var sin_psition_left: AnimatedSprite2D = $SinPistonLeft
@onready var sin_psition_left_up: AnimatedSprite2D = $SinPistonLeft/SinPsitonLeftUp
@onready var sin_psition_right: AnimatedSprite2D = $SinPistonRight
@onready var sin_psition_right_up: AnimatedSprite2D = $SinPistonRight/SinPsitonRightUp

# 恶魔头装饰
@onready var sin_arm_left: Sprite2D = $SinArmLeft
@onready var sin_arm_right: Sprite2D = $SinArmRight

# 锁链
@onready var chainlink_left: Sprite2D = $ChainlinkLeft
@onready var chainlink_right: Sprite2D = $ChainlinkRight

# 路
@onready var road: Sprite2D = $Road1
@onready var tile_map: GameMap = $TileMapLayer

# 关卡刻度
@onready var sin_wheel: Sprite2D = $HpAndLevelIndex/SinWheel

# 审判小人
@onready var judgement: AnimatedSprite2D = $judgement

# 光链攻击设置脚本
@onready var chain_attack_set: ChainAttackSet = $ChainAttackSet

@export var back_speed: float = 43.0 # 背景板的移动速度
@export var chainlink_speed: float = 115.0 # 锁链的移动速度 - 也是地图的移动速度
@export var child_level_index : int # 小关卡索引

var tile_map_y: int = 2 # 起始地板的 y 层
var back_move: bool = false

var back_px: float = 0 # 背景板已经移动过的距离
var link_px: float = 0 # 锁链的移动距离
var road_px: float = 0 # 路的移动距离
var tile_px: float = 0 # 地板移动距离

# 公用补间
var _tween: Tween
var _first_calrtop: Array[Caltrop] = []
var this_time_added: bool = true # 地刺添加控制

var _frame_counter: int = 0 # 检测帧

func _ready() -> void:
	
	# 初始设置齿轮不播放
	sin_gears_left.speed_scale = 0.0
	sin_gears_right.speed_scale = 0.0
	
	LevelManager._reset_state_normal() # 重置全局状态
	LevelManager.game_map = $TileMapLayer # 地板索引
	LevelManager.level_index = 9 # 设置关卡
	LevelManager.child_level_index = child_level_index # 小关卡索引
	
	# 玩家死亡
	LevelBus.hero_died.connect(func(_hero_pos: Vector2i): set_process(false))
	LevelBus.hero_died_no_pos.connect(func(): set_process(false))
	
	LevelBus.hero_already.connect(func(): _add_first_calrtop()) # 摆放初始上下两排地刺
	LevelBus.hero_get_hurt.connect(
		func(attacker: Variant):
			var attacker_name: String = attacker.get_global_name()
			if attacker_name == "Caltrop": # 这里传过来的是Gd脚本资源而非实例
				LevelBus.hero_died.emit(LevelManager.hero.global_position + LevelManager.hero.size / 2 - Vector2(0, 10)) # 从普通管卡脚本cv过来的硬编码
	)
	
	await get_tree().create_timer(1.0).timeout
	_start()

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_action_pressed("ui_regame"):
			SceneHelper._reto_level(LevelManager.level_index)

# 启动
func _start() -> void:
	_tween = TweenHelper.reset(self, _tween)
	
	_tween.tween_property(sin_psition_left, "position", Vector2(115.0, 100.0), 0.1)
	_tween.parallel().tween_property(sin_psition_right, "position", Vector2(1166.0, 100.0), 0.1)
	_tween.parallel().tween_callback(LevelBus.true_end_shake.emit)  # 屏幕震动
	
	_tween.tween_property(sin_arm_left, "position", sin_arm_left.position + Vector2(0, 3), 0.075)
	_tween.parallel().tween_property(sin_arm_right, "position", sin_arm_right.position + Vector2(0, 3), 0.075)
	
	_tween.tween_property(sin_arm_left, "position", sin_arm_left.position + Vector2(0, -3), 0.075)
	_tween.parallel().tween_property(sin_arm_right, "position", sin_arm_right.position + Vector2(0, -3), 0.075)
	
	_tween.tween_callback(
		func():
			sin_psition_left.play("default")
			sin_psition_left_up.play("default")
			sin_psition_right.play("default")
			sin_psition_right_up.play("default")
	)
	
	_tween.tween_interval(0.5)
	
	# 跳跃 回收部分
	_tween.tween_property(sin_psition_left, "position", Vector2(115.0, -37), 0.1)
	_tween.parallel().tween_property(sin_psition_right, "position", Vector2(1166.0, -37), 0.1)
	_tween.parallel().tween_callback(LevelBus.true_end_shake.emit).set_delay(0.1)  # 屏幕震动
	
	_tween.parallel().tween_property(sin_arm_left, "position", Vector2(253.0, 371.0), 0.1)
	_tween.parallel().tween_property(sin_arm_right, "position", Vector2(1029.0, 371.0), 0.1)
	
	_tween.parallel().tween_property(sin_wheel, "rotation_degrees", -72.0, 0.1) # 关卡标识转动
	
	# 锁链与地板下垂
	_tween.parallel().tween_property(road, "position", road.position + Vector2(0, 10), 0.3)
	_tween.parallel().tween_property(chainlink_left, "position", chainlink_left.position + Vector2(0.0, 10), 0.3)
	_tween.parallel().tween_property(chainlink_right, "position", chainlink_right.position + Vector2(0.0, 10), 0.3)
	_tween.parallel().tween_property(tile_map, "position", tile_map.position + Vector2(0.0, 10), 0.3)
	
	# 齿轮启动部分
	_tween.tween_method(_sin_gears_fps_change, 0.0, 0.4, 0.8)
	_tween.parallel().tween_callback(func(): _background_state_change())
	_tween.parallel().tween_callback(func(): _sin_gears_fps_change(1.0)).set_delay(1)
	
	_tween.parallel().tween_callback(func(): _first_calrtop_delete()).set_delay(0.25) # 初排地刺处理
	
	_tween.tween_callback(func(): chain_attack_set._start(self)) # 闪光链条攻击的开始

# 成功结束 -> 如果是死亡的话直接调regame
func _end() -> void:
	judgement.show()
	judgement.stop()
	judgement.play("default")

# 齿轮动画转速设置
func _sin_gears_fps_change(value: float) -> void:
	sin_gears_left.speed_scale = value
	sin_gears_right.speed_scale = value

# 背景移动部分
func _background_state_change() -> void:
	back_move = !back_move

# 背景板移动部分
func _process(delta: float) -> void:
	
	# 额外的帧检测
	_frame_counter += 1
	if _frame_counter >= 10:
		_frame_counter = 0
		LevelBus.delta_judge.emit(LevelHelper._get_map_loacl(LevelManager.hero))

	if back_move:
		background.position.y -= back_speed * delta # 背景板移动
		back_px += back_speed * delta # 距离变化
		if back_px >= 656 * 0.65:
			background.position.y = 0 # 重置
			back_px = 0.0
		chainlink_left.position.y -= chainlink_speed * delta
		chainlink_right.position.y -= chainlink_speed * delta
		road.position.y -= chainlink_speed * delta # 路和锁链的移动速度一致
		tile_map.position.y -= chainlink_speed * delta # 地板也是同步移动
		
		link_px += chainlink_speed * delta
		road_px += chainlink_speed * delta
		
		tile_px += chainlink_speed * delta
		 
		if link_px >= 200 * 0.5:
			chainlink_left.position.y = 88.0 + 10
			chainlink_right.position.y = 88.0 + 10
			link_px = 0.0
		if road_px >= 600 * 0.664:
			road.position.y = 31.0 + 10
			road_px = 0.0
		
		# 地板移动 - 地刺/光柱 地板不用复位
		# 每次添加地刺的时候的移动的距离
		
		if tile_px >= 50.0 and this_time_added:
			this_time_added = false
			_add_caltrop()
		
		if tile_px >= 67.0:
			this_time_added = true
			tile_px = 0.0

# 添加最初的地刺组
func _add_first_calrtop() -> void:
	for i in range(5, 12):
		_first_calrtop.append(LevelHelper._add_entity_at_map(Vector2i(i, tile_map_y), LevelHelper.CALTROP)) # 上面一排
		_first_calrtop.append(LevelHelper._add_entity_at_map(Vector2i(i, tile_map_y + 6), LevelHelper.CALTROP)) # 下面一排
	tile_map_y += 1
# 第一列地刺的清除
func _first_calrtop_delete() -> void:
	for caltrop: Caltrop in _first_calrtop:
		caltrop.type = 3 # 赋予类型
		caltrop._is_working = false # 设置特定条件
		caltrop._anima_change() # 内部清除方法传递
	var spe_add_calrtop: Array[Caltrop] = []
	for i in range(5, 12): # 特殊处理 补下面一行的空缺
		spe_add_calrtop.append(LevelHelper._add_entity_at_map(Vector2i(i, tile_map_y + 6), LevelHelper.CALTROP)) # 下面一排
	await get_tree().create_timer(0.6).timeout
	for caltrop: Caltrop in spe_add_calrtop:
		caltrop.type = 3 # 赋予类型
		caltrop._is_working = false # 设置特定条件
		caltrop._anima_change() # 内部清除方法传递

# 开始活动过后没隔一段时间放置带生命周期的地刺 当然初始也要放 并且设置一个开启生命周期信号
func _add_caltrop() -> void:
	# 5 -> 2 / 8
	for i in range(5, 12):
		LevelHelper._add_entity_at_map(Vector2i(i, tile_map_y), LevelHelper.CALTROP, 3) # 上面一排
		LevelHelper._add_entity_at_map(Vector2i(i, tile_map_y + 7), LevelHelper.CALTROP, 3) # 下面一排
	tile_map_y += 1
