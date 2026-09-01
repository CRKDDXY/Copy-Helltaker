class_name Level extends Control

@export var stoen: Dictionary # 石头纹理编码

@onready var tile_map: GameMap = $Shake/TileMapLayer # 地图
@onready var pause_ui: PauseUi = $PauseUi # 暂停界面

# 初始的时候需要设置格子
func _ready() -> void:
	tile_map._set_box_type.call_deferred(stoen) # 修改石头纹理
