extends Node

# 对话控制器

# [Array[Vector2i]: Array[CcData]]
@export var is_talked: Dictionary = {
	[Vector2i(13,3)]: [],
	[Vector2i(11,4)]: [],
	[Vector2i(14,4)]: [],
	[Vector2i(8,5),Vector2i(7,6)]: [],
	[Vector2i(7,4),Vector2i(6,3)]: [],
	[Vector2i(7,0),Vector2i(6,1)]: [],
	[Vector2i(2,1)]: [],
	[Vector2i(2,3)]: [],
	[Vector2i(3,4),Vector2i(4,5)]: [],
} # 某个对象是否已经对话过了

@export var is_talked_lovesign: Dictionary = {
	[Vector2i(13,3)]: "Lucifer",
	[Vector2i(11,4)]: "Justice",
	[Vector2i(14,4)]: "Modeus",
	[Vector2i(8,5),Vector2i(7,6)]: "Pandemonica",
	[Vector2i(7,4),Vector2i(6,3)]: "Malina",
	[Vector2i(7,0),Vector2i(6,1)]: "Zdrada",
	[Vector2i(2,1)]: "Azazel",
	[Vector2i(2,3)]: "Cerberus",
	[Vector2i(3,4),Vector2i(4,5)]: "Judgement",
} # 某个对象是否已经对话过了

@export var _police: Array[CcData]
@export var _end: Array[CcData]
@export var _continue: Array[CcData]


func _ready() -> void:
	LevelBus.moved_pos.connect(_hero_moved_at)
	LevelBus.level_11_seleted.connect(_level_11_seleted)
	LevelManager.level_11_end = false

func _hero_moved_at(hero_pos: Vector2i) -> void:
	if hero_pos == Vector2i(2, 5): # 和警察对话
		_talk_with_police()
		return
	# 遍历所有 key（每个 key 是一组格子）
	var matched_key: Variant = null
	for key: Array in is_talked:
		if key.find(hero_pos) != -1:
			matched_key = key
			break
	if matched_key == null:
		return
	# 显性转换成ccdata
	var cc_datas: Array[CcData] = []
	var who: String = is_talked_lovesign[matched_key]
	cc_datas.assign(is_talked[matched_key])
	CcBus.help_bus.emit(cc_datas)
	LevelBus.talked_with.emit(who)
	# 触发后移除该 key，防止二次触发
	is_talked.erase(matched_key)
	is_talked_lovesign.erase(matched_key)

# 和警察的对话 涉及游戏是否结束
func _talk_with_police() -> void:
	CcBus.help_bus.emit(_police)

func _level_11_seleted(index: int) -> void:
	if index == 0:
		for c: CcData in _end:
			CcBus.help_content_additional.emit(c)
		LevelManager.level_11_end = true # 结束标志位
	elif index == 1:
		CcBus.help_content_additional.emit(_continue[0])
		LevelManager.hero._easy_move(Vector2(0, -1))
