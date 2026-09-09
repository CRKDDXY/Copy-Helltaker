class_name GameMap extends TileMapLayer

var entity_map: Dictionary # 初始放置的格子的坐标 {对象: 位置} -> 不是位置-对象 是因为可以适配同一地块不只一个对象的情况
var coord_to_entities: Dictionary # 反向映射表 {位置: [对象数组]}

func _ready() -> void:
	_init_entity_map.call_deferred() # 获取全部瓦片地址并且创建映射字典

# 初始所有格子对象的本地坐标
func _init_entity_map() -> void:
	for child in get_children():
		_entity_map_change(child) # 初始到双表内

# 改石头纹理的 - 预设硬编码 {坐标: 纹理}
# 当然还是得加上一些校验
func _set_box_type(box: Dictionary) -> void:
	for coord: Vector2i in box:
		for entity: Node in coord_to_entities[coord]: # 在反表数组内找对象
			if entity is Box:
				entity.type = box[coord]
				break

# 修改对象的本地坐标映射
func _entity_map_change(node: Node) -> void:
	var old_coord: Variant = entity_map.get(node)  # 获取传入节点的老坐标 显性为Vector2i
	var new_coord: Vector2i = local_to_map(node.position) # 获取对象新的本地坐标
	# 如果新老坐标一样
	if old_coord == new_coord:
		return
	# 更新正向映射
	entity_map[node] = new_coord # 设置正表的新坐标
	# 反向表处理
	# 从旧坐标移除
	if old_coord != null:
		if coord_to_entities.has(old_coord):
			(coord_to_entities[old_coord] as Array).erase(node)
	# 添加到新坐标
	var entities_at_new: Array = coord_to_entities.get_or_add(new_coord, [])
	entities_at_new.append(node)

# 获取某个tile坐标下的所有对象
func _get_entities_at(coord: Vector2i) -> Array:
	return coord_to_entities.get(coord, [])

# hero/玩家专用部分
# 获取该坐标的对应格子位置 此处封装给关卡管理器用
func _try_move(pos: Vector2, dir: Vector2i) -> bool:
	var goal_pos: Vector2i = local_to_map(pos) + dir # 获取目标位置: 玩家位置+移动方向
	# _get_entities_at(goal_pos) 获取该位置上的对象组
	var occupy: Array = _get_entities_at(goal_pos)
	#for node in _get_entities_at(goal_pos):
		#print(node.name) # 可能出现 骷髅 + 地刺 等组合
	return occupy.size() == 0
