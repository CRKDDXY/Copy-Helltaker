extends Node

# 跳转辅助

func _reto_level(index: int) -> void:
	match index:
		1: SceneManager.change_scene_async("res://scene/level/l/level_1.tscn", true)
