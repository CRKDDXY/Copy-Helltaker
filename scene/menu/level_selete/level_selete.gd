class_name LevelSelete extends Control

# 章节选择

@onready var levels: HBoxContainer = $Levels
@onready var level_title: Label = $LevelTitle

var index: int = 0 # 从正确的格子开始
var titles: Array[String] = [
	"", # 占位 0
	"第一章 - 疲倦恶魔",
	"第二章 - 魅魔",
	"第三章 - 三头犬",
	"第四章 - 毒舌恶魔",
	"第五章 - 碧池恶魔",
	"第六章 - 好奇天使",
	"第七章 - 绝赞恶魔",
	"第八章 - 地狱CEO",
	"第九章 - 审判",
	"第十章 - 结局",
	"", # 占位 11
	"奖励章 - 地狱考试王"
]

var _working: bool = false

# 初始化
func _ready() -> void:
	_reset.call_deferred()

func _input(event: InputEvent) -> void:
	if _working == false:
		return
	if event is InputEventKey:
		if event.is_action_pressed("ui_left"):
			_change_selete(-1)
		elif event.is_action_pressed("ui_right"):
			_change_selete(1)
		elif event.is_action_pressed("ui_accept"):
			_working = false
			# 跳转的时候注意减去占位的
			if index < 11:
				if index == 1:
					await get_tree().process_frame # 因为menu里面会直接调用对话 所以和这个空格输入隔开
					LevelBus.choose_level_first.emit() # 这里进去会调一段对话
				else:
					SceneHelper._reto_level(index)
			elif index == 12:
				SceneHelper._reto_level(index - 1)
				

# 重置到选中第一个
func _reset() -> void:
	index = 0
	for child in levels.get_children():
		if child is TextureRect:
			child.modulate.a = 0.35
			child.get_node("TextureRect").hide()
	_change_selete(1)

# 查找下一个正确的格子位置
func _look_for_level_slot(dir: int) -> void:
	index += dir
	if index < 0:
		index = levels.get_child_count() - 1
	elif index > levels.get_child_count() - 1:
		index = 0
	var level_slot: Control = levels.get_child(index)
	if level_slot is TextureRect:
		level_slot.get_node("TextureRect").show() # 显示新的
		level_slot.modulate.a = 1.0
		level_title.text = titles[index] # 标题
		if index == 12:
			level_title.modulate = Color(0.902, 0.302, 0.302)
		else:
			level_title.modulate = Color(1.0, 1.0, 1.0, 1.0)
	else:
		_look_for_level_slot(dir)

# 注意占位用的Control
func _change_selete(dir: int) -> void:
	var level_slot: Control = levels.get_child(index)
	if level_slot is TextureRect: # 防出错
		level_slot.get_node("TextureRect").hide() # 旧的hide掉
		level_slot.modulate.a = 0.35
	_look_for_level_slot(dir) # 递归找格子
