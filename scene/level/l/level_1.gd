class_name Level1 extends Control

@onready var tile_map: GameMap = $TileMapLayer

# 初始的时候需要设置格子
func _ready() -> void:
	_set_box_texture_type.call_deferred()

# 硬编码设置石头纹理 -> 丑陋的硬编码 我没找到更好的设置方法
func _set_box_texture_type() -> void:
	tile_map._set_box_type(
		{ 
			Vector2i(6,6): 2,
			Vector2i(9,5): 7,
			Vector2i(8,6): 3
		}
	)
