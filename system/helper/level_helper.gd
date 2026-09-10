class_name LevelHelper

const SK_HURT: PackedScene = preload("res://scene/level/decoration/skeleton_hurt/skeleton_hurt.tscn") # 大受击效果
const SMALL_HURT: PackedScene = preload("res://scene/level/decoration/box/small_hurt/small_hurt.tscn") # 小受击效果
const MOVE_BUBBLE: PackedScene = preload("res://scene/level/decoration/move_bubble/move_bubble.tscn") # 移动气泡

# 判定并且返回某个位置上是否有某个对象
static func _has_type(entitys: Array, type) -> Node:
	for entity in entitys:
		if is_instance_of(entity, type):
			return entity
	return null

# 在地图的指定位置上添加一个特效
static func _vfx_add(pos: Vector2, vfx: PackedScene) -> void:
	var v: Vfx = vfx.instantiate()
	LevelManager.game_map.add_child(v)
	v.position = pos # 设置位置
	v._start() # 开始播放 - 该方法播放结束会直接回收

# 打包方法 -> 这里只是传递了一次
static func _try_move(pos: Vector2, dir: Vector2i) -> Array:
	return LevelManager.game_map._try_move(pos, dir)
# 更新位置双表
static func _updata_map(node: Node) -> void:
	LevelManager.game_map._entity_map_change(node)
# 从表中删除对象
static func _delete_map(node: Node) -> void:
	LevelManager.game_map._entity_unmap(node)
# 获取某个对象的位置 一般是玩家用
static func _get_map_loacl(node: Node) -> Vector2i:
	return LevelManager.game_map._get_map_loacl(node)
