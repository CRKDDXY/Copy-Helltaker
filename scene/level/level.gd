class_name Level extends Control

# 关卡统一复用脚本

@export var level_index: int # 关卡编号
@export var stoen: Dictionary # 石头纹理编码
@export var steps: int # 关卡步数
@export var level_tag: String # 关卡罗马编号

@export var help_cc: Array[CcData] # 提示部分
@export var end_cc: Array[CcData] # 关卡完成部分

@onready var tile_map: GameMap = $Shake/TileMapLayer # 地图
@onready var pause_ui: PauseUi = $PauseUi # 暂停界面

@onready var _help: HelpOrEnd = $Help

# 初始的时候需要设置格子
func _ready() -> void:
	LevelManager.game_state = LevelManager.GAME_STATE.NORMAL # 重置状态
	
	LevelManager.game_map = tile_map # 放到全局去管理
	tile_map._set_box_type.call_deferred(stoen) # 修改石头纹理
	
	LevelBus.level_pass.connect(func(): _help._normal.call_deferred(end_cc)) # 跳过本关
	LevelManager.level_index = level_index # 设置对应关卡编号 判定选项的时候会用到
	
	_help._set_step.call_deferred(steps) # 设置起始步数
	_help._set_level_tag.call_deferred(level_tag) # 设置编号

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_action_pressed("ui_regame"): # R键盘 这里切记要禁止连着按 不然异步加载界面会出问题 加个小延迟
			SceneHelper._reto_level(level_index) # 重新开始本局
		elif event.is_action_pressed("ui_help"):
			_help._normal(help_cc) # 获取提示语 -> 这里不会切换状态 依旧可以吃SET状态 -> 正好不与help下的对话冲突 且适配暂停

# 死亡
func _died() -> void:
	if LevelManager.game_state != LevelManager.GAME_STATE.SET:
		LevelBus.hero_died.emit(LevelManager.hero.position)
