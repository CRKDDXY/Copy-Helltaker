class_name SceneHelper

# 跳转辅助
static func _reto_level(index: int) -> void:
	# print_stack()
	match index:
		1: SceneManager.change_scene_async("res://scene/level/l/level_1.tscn", true)
		2: SceneManager.change_scene_async("res://scene/level/l/level_2.tscn", true)
		3: SceneManager.change_scene_async("res://scene/level/l/level_3.tscn", true)
		4: SceneManager.change_scene_async("res://scene/level/l/level_4.tscn", true)
		5: SceneManager.change_scene_async("res://scene/level/l/level_5.tscn", true)
		6: SceneManager.change_scene_async("res://scene/level/l/level_6.tscn", true)
		7: SceneManager.change_scene_async("res://scene/level/l/level_7.tscn", true)
		8: SceneManager.change_scene_async("res://scene/level/l/level_8.tscn", true)
		9: SceneManager.change_scene_async("res://scene/level/l/level9/level_9_stage_1.tscn", true)
		_: SceneManager.change_scene_async("res://scene/menu/menu.tscn", true) # 错误的关卡号默认向主菜单跳转
