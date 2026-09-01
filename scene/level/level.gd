class_name Level extends Control

# 关卡统一复用脚本

@export var stoen: Dictionary # 石头纹理编码

@onready var tile_map: GameMap = $Shake/TileMapLayer # 地图
@onready var pause_ui: PauseUi = $PauseUi # 暂停界面

# 初始的时候需要设置格子
func _ready() -> void:
	LevelManager.game_state = LevelManager.GAME_STATE.NORMAL # 重置状态
	tile_map._set_box_type.call_deferred(stoen) # 修改石头纹理

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_action_pressed("ui_accept"):
			_died()

func _died() -> void:
	if LevelManager.game_state != LevelManager.GAME_STATE.SET:
		LevelBus.hero_died.emit(LevelManager.hero.position)
