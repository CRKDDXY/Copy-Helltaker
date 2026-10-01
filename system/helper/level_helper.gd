class_name LevelHelper

const SK_HURT: PackedScene = preload("res://scene/level/decoration/skeleton_hurt/skeleton_hurt.tscn") # 大受击效果
const SMALL_HURT: PackedScene = preload("res://scene/level/decoration/box/small_hurt/small_hurt.tscn") # 小受击效果
const MOVE_BUBBLE: PackedScene = preload("res://scene/level/decoration/move_bubble/move_bubble.tscn") # 移动气泡
const HERO_HURT: PackedScene = preload("res://scene/level/decoration/hurt/hurt.tscn") # 角色受伤的血液
const KEY: PackedScene = preload("res://scene/level/decoration/key/key_vfx/key_vfx.tscn") # 捡钥匙或者开门

const BOX: PackedScene = preload("res://scene/level/decoration/box/box.tscn") # 石头
const CALTROP: PackedScene = preload("res://scene/level/decoration/caltrop/caltrop.tscn") # 地刺
const CHAIN: PackedScene = preload("res://scene/level/decoration/chain_attack/chain_attack.tscn") # 锁链
const EASTER_EGG: PackedScene = preload("res://scene/level/decoration/easter_egg/easter_egg.tscn") # 彩蛋

const WRECKAGE: PackedScene = preload("res://scene/entity/enemy/skeleton/wreckage/wreckage.tscn") # 骷髅兵的残骸

const EASTER_EGG_CCDATA_1: Array[CcData] = [preload("res://resource/cc_data/easter_egg/type0/1.tres")] # 彩蛋对话1
const EASTER_EGG_CCDATA_2: Array[CcData] = [preload("res://resource/cc_data/easter_egg/type1/1.tres")] # 彩蛋对话2
const EASTER_EGG_CCDATA_3: Array[CcData] = [preload("res://resource/cc_data/easter_egg/type2/1.tres")] # 彩蛋对话3

# 第七关末尾对话用信号加进去 选那个都是对的
const LEVEL_7_END_1: CcData = preload("res://resource/cc_data/level/7/end/3.tres")
const LEVEL_7_END_2: CcData = preload("res://resource/cc_data/level/7/end/4.tres")

# 第八关
const LEVEL_8_END_1: CcData = preload("res://resource/cc_data/level/8/end/8.tres")
const LEVEL_8_END_2: CcData = preload("res://resource/cc_data/level/8/end/7.tres")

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
	v.z_index = 1 # 设置图层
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
# 在代码这边向某个地块添加对象
static func _add_entity_at_map(local_pos: Vector2i, entity: PackedScene, type: int = 0) -> Node:
	return LevelManager.game_map._entity_add(local_pos, entity, type)

# 判断玩家脚下是否有地刺
static func _stand_on_caltrop(hero: TextureRect) -> bool:
	var hero_local: Vector2i = _get_map_loacl(hero) # 获取玩家本地位置
	# print(hero_local) # 测试用 判定胜利点位
	var hero_stand_array: Array = LevelManager.game_map._get_entities_at(hero_local)
	# 新增判定地刺状态
	var caltrop: Caltrop = _has_type(hero_stand_array, Caltrop)
	if caltrop == null:
		return false
	elif caltrop.type == 0:
		return true
	return caltrop._is_working # 不是固定状态的情况下放回地刺本次的状态

# 对象移动
static func _entity_move(value: Vector2, entity: Node) -> void:
	entity.position = value
