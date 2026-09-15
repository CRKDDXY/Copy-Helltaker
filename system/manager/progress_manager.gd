extends Node

# 游戏进程管理

var first_entered_game: bool = true # 主页 首次进入游戏
var easter_egg_data: EasterEggFindData

const SAVE_PATH := "user://easter_egg_find_data.tres"

# 全局自动加载过后自动读取
func _ready() -> void:
	load_data()
	LevelBus.easter_egg_find.connect(_hold_easter_egg_type)

# 设置数据
func _hold_easter_egg_type(type: int):
	easter_egg_data.find[type] = true
	save_data() # 设置完毕过后储存

# 存
func save_data() -> void:
	var err := ResourceSaver.save(easter_egg_data, SAVE_PATH)
	if err != OK:
		push_error("彩蛋存档保存失败: %s" % err)

# 读
func load_data() -> void:
	if ResourceLoader.exists(SAVE_PATH):
		var loaded := ResourceLoader.load(SAVE_PATH)
		if loaded is EasterEggFindData:
			easter_egg_data = loaded
		else:
			easter_egg_data = EasterEggFindData.new() # 存档类型不匹配 重新创一个
	else:
		easter_egg_data = EasterEggFindData.new()
