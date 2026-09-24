class_name Level extends Control

# 关卡统一复用脚本

@export var level_index: int # 关卡编号

@export var stoen: Dictionary # 石头纹理编码
@export var caltrop: Dictionary # 地刺坐标
@export var easter_egg: Dictionary # 彩蛋碎片

@export var steps: int # 关卡步数
@export var level_tag: String # 关卡罗马编号

# 文本部分
@export var help_cc: Array[CcData] # 提示部分
@export var end_cc: Array[CcData] # 关卡完成部分

@export var success_pos: Array[Vector2i] # 本关的胜利位置

@onready var dialogueback: TextureRect = $Help/DialogueBack # 对话背景板

@onready var tile_map: GameMap = $Shake/TileMapLayer # 地图
@onready var pause_ui: PauseUi = %PauseUi # 暂停界面

@onready var _help: HelpOrEnd = %Help

# 初始的时候需要设置格子
func _ready() -> void:
	
	LevelManager.selete_index = 0 # 重置选择次数
	LevelManager.will_die = false # 重置最后一次移动的标志位
	LevelManager.game_state = LevelManager.GAME_STATE.NORMAL # 重置状态
	LevelManager.game_map = tile_map # 放到全局去管理
	LevelManager.game_steps = steps # 记录初始步数
	
	
	LevelManager.level_index = level_index # 设置对应关卡编号 判定选项的时候会用到
	LevelManager.child_level_index = 0 # 关卡的小索引重置为 0
	
	LevelBus.step_change.connect(_step_updata) # 步数减1
	LevelBus.level_pass.connect(func(): _help._normal.call_deferred(end_cc)) # 跳过本关
	LevelBus.judge_success.connect(_judge_success) # 判定是否成功了
	LevelBus.hero_already.connect(_add_caltrop) # 添加地刺
	LevelBus.hero_already.connect(_add_easter_egg) # 添加彩蛋
	
	CcBus.hide_dialogueback.connect(func(state: bool): dialogueback.visible = state)
	
	tile_map._set_box_type.call_deferred(stoen) # 修改石头纹理
	
	_help._set_step.call_deferred(steps, 0) # 设置起始步数
	_help._set_level_tag.call_deferred(level_tag) # 设置编号

# 添加地刺部分
func _add_caltrop() -> void:
	for loacl_pos: Vector2i in caltrop:
		LevelHelper._add_entity_at_map(loacl_pos, LevelHelper.CALTROP, caltrop[loacl_pos])
# 添加彩蛋部分
func _add_easter_egg() -> void:
	for loacl_pos: Vector2i in easter_egg:
		LevelHelper._add_entity_at_map(loacl_pos, LevelHelper.EASTER_EGG, easter_egg[loacl_pos])

# 重置和提示部分
func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_action_pressed("ui_regame") and LevelManager._can_reset_game(): # R键盘 这里切记要禁止连着按 不然异步加载界面会出问题 加个小延迟
			SceneHelper._reto_level(level_index) # 重新开始本局
		elif event.is_action_pressed("ui_help") and LevelManager._can_get_help() and [8].find(level_index) == -1: # 第八关没有提示 做特殊处理
			_help._normal(help_cc, false) # 获取提示语 -> 这里不会切换状态 依旧可以吃SET状态 -> 正好不与help下的对话冲突 且适配暂停

# 步数更新
func _step_updata(cost: int) -> void:
	if cost == 0:
		return
	if steps != 0:
		steps = max(0, steps - cost) # 至少保留一次行动次数
		if steps == 0:
			LevelManager.will_die = true # 下一步不论是否移动都会死亡
		LevelManager.game_steps = steps # 记录新步数 其他地方可以需要调用
	else:
		_died() # 玩家死亡
	_help._set_step(steps, cost)

# 玩家死亡
func _died() -> void:
	LevelBus.hero_died.emit(LevelManager.hero.global_position + LevelManager.hero.size / 2 - Vector2(0, 10)) # 依旧是神秘的对位置硬编码

# 判定是否结束
func _judge_success() -> void:
	var hero_pos: Vector2i = LevelHelper._get_map_loacl(LevelManager.hero) # 获取玩家位置
	# print(hero_pos) # 用来找对话点位的
	if success_pos.find(hero_pos) != -1: # 玩家在能获胜的位置
		_help._normal(end_cc)
