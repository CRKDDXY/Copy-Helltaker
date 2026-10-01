class_name GameMap extends TileMapLayer

var entity_map: Dictionary # 初始放置的格子的坐标 {对象: 位置} -> 不是位置-对象 是因为可以适配同一地块不只一个对象的情况
var coord_to_entities: Dictionary # 反向映射表 {位置: [对象数组]}

# 某个地块的正确坐标(9, 3) 正确坐标系
const TILE_SIZE := 67.0 # 地块大小

func _ready() -> void:
	_init_entity_map.call_deferred() # 获取全部瓦片地址并且创建映射字典

# 初始所有格子对象的本地坐标
func _init_entity_map() -> void:
	for child in get_children():
		_entity_map_change(child) # 初始到双表内
		# print(child.name, "  ", entity_map[child])

# 改石头纹理的 - 预设硬编码 {坐标: 纹理}
# 当然还是得加上一些校验
func _set_box_type(box: Dictionary) -> void:
	for coord: Vector2i in box:
		for entity: Node in coord_to_entities[coord]: # 在反表数组内找对象
			if entity is Box:
				entity.type = box[coord]
				break

# 坐标校准
func corrected_map_to_local(local_pos: Vector2i) -> Vector2:
	var ref_world: Vector2 = LevelManager.base_hero_pos # 任取一个正确的坐标
	var raw: Vector2 = map_to_local(local_pos)
	var dx: float = round((raw.x - ref_world.x) / TILE_SIZE) * TILE_SIZE + ref_world.x
	var dy: float = round((raw.y - ref_world.y) / TILE_SIZE) * TILE_SIZE + ref_world.y
	return Vector2(dx, dy)
# 地刺类型的添加 需要设定地刺的状态 -> 是否会因为步数变化而起落
func _is_caltrop(pos: Vector2, caltrop: Caltrop, t: int) -> void:
	caltrop.position = pos
	caltrop._set_type(t) # 设置生命周期类型
# 在代码这边向某个地块添加对象
func _entity_add(local_pos: Vector2i, entity: PackedScene, type: int = 0) -> Node:
	var e: Node = entity.instantiate() # 初始化
	
	# 公共设置
	add_child(e)
	e.position = corrected_map_to_local(local_pos) # 坐标校准
	_entity_map_change(e) # 实例完过后并且向双表中添加它
	
	# 具体设置
	if e is Caltrop: # 地刺类型的添加 - 设置状态
		_is_caltrop(corrected_map_to_local(local_pos), e, type)
	elif e is EasterEgg:
		e.type = type
	elif e is ChainAttack:
		e._anyway = (type == 0)
	
	return e # 新增返回添加对象的索引

# 修改对象的本地坐标映射
func _entity_map_change(node: Node) -> void:
	if node == null: # 先要判定这个对象是否存在
		return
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

# 从双表中移除节点
func _entity_unmap(node: Node) -> void:
	if node == null:
		return
	# 从正向表取旧坐标（顺便移除）
	if not entity_map.has(node):
		return
	var old_coord: Vector2i = entity_map[node]
	entity_map.erase(node)
	# 从反向表对应坐标的数组里移除
	if coord_to_entities.has(old_coord):
		var arr: Array = coord_to_entities[old_coord]
		arr.erase(node)
		# 数组空了就删掉这个 key，避免反向表堆积空数组
		if arr.is_empty():
			coord_to_entities.erase(old_coord)
	node.queue_free() # 从地图上移除了一般来说也就是用不着了 去掉即可

# 获取某个tile坐标下的所有对象
func _get_entities_at(coord: Vector2i) -> Array:
	return coord_to_entities.get(coord, [])

# hero/玩家专用部分
# 获取该坐标的对应格子位置 此处封装给关卡管理器用
func _try_move(pos: Vector2, dir: Vector2i) -> Array:
	var goal_pos: Vector2i = local_to_map(pos) + dir # 获取目标位置: 玩家位置+移动方向
	return _get_entities_at(goal_pos) # 返回过去用同一个补间操作 避免分开

# 返回某个对象当前的位置
func _get_map_loacl(node: Node) -> Vector2i:
	return entity_map.get(node)
