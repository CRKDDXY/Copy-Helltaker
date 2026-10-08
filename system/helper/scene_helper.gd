class_name SceneHelper

# 跳转辅助
static func _reto_level(index: int) -> void:
	# print_stack()
	if LevelManager.child_level_index > 0 and index == 9:
		_reto_level_mini()
		return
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
		10: SceneManager.change_scene_async("res://scene/level/l/home/page/home_page.tscn", true)
		11: SceneManager.change_scene_async("res://scene/level/l/home/home.tscn", true)
		_: SceneManager.change_scene_async("res://scene/menu/menu.tscn", true) # 错误的关卡号默认向主菜单跳转

# 更具体的小关卡跳转
static func _reto_level_mini() -> void:
	if LevelManager.level_index == 9:
		match LevelManager.child_level_index:
			2: SceneManager.change_scene_async("res://scene/level/l/level9/boss_room/boss_room_1.tscn", true)
			3: SceneManager.change_scene_async("res://scene/level/l/level9/boss_room/boss_room_2.tscn", true)
			4: SceneManager.change_scene_async("res://scene/level/l/level9/boss_room/boss_room_3.tscn", true)
			5: SceneManager.change_scene_async("res://scene/level/l/level9/boss_room/boss_room_4.tscn", true)

# 彩蛋场景
static func _easter_egg() -> void:
	SceneManager.change_scene_async("res://scene/level/l/easter_egg_end/easter_egg_end.tscn")

# 制作者名单
static func _to_credits() -> void:
	SceneManager.change_scene_async("res://scene/credits/credits.tscn", true)
