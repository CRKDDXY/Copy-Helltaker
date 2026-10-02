class_name Roads extends Node2D

const ROAD: PackedScene = preload("res://scene/level/l/level9/boss_room/road.tscn")

# 在尾部新增
func _add_new_road() -> void:
	var new_road: Sprite2D = ROAD.instantiate()
	add_child(new_road)
	new_road.position.y = (get_child_count() - 1) * 600
