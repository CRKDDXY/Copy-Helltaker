class_name GameMap extends TileMapLayer

var entity_map: Dictionary # 初始放置的格子的坐标

func _ready() -> void:
	_init_entity_map.call_deferred()

# 初始所有格子对象的本地坐标
func _init_entity_map() -> void:
	for child in get_children():
		entity_map[local_to_map(child.position)] = child

# 改石头纹理的 - 预设硬编码 {坐标: 纹理}
# 当然还是得加上一些校验
func _set_box_type(box: Dictionary) -> void:
	for key in box:
		var node: Node = entity_map[key]
		if node and node is Box:
			node.type = box[key]
