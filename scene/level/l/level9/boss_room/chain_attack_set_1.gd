class_name ChainAttackSet extends Node

var boss_room: BossRoom = null

func _start(room_node: Node) -> void:
	boss_room = room_node # 获取索引 -> 横向链条的实时取值
	LevelHelper._add_entity_at_map(Vector2(11, boss_room.tile_map_y + 3) ,LevelHelper.CHAIN, 0) # 末尾type 0竖 1横
