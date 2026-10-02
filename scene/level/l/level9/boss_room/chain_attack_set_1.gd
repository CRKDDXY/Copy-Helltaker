class_name ChainAttackSet extends Node

var boss_room: BossRoom = null

func _start(room_node: Node) -> void:
	await get_tree().create_timer(1.5).timeout
	boss_room = room_node # 获取索引 -> 横向链条的实时取值
	
	# 开始
	await _once_attack({5: 0})
	await _once_attack({6: 0})
	await _once_attack({7: 0})
	await _once_attack({8: 0})
	await _once_attack({9: 0})
	await _once_attack({11: 0})
	await _once_attack({10: 0})
	await _once_attack({9: 0})
	await _once_attack({8: 0})
	await _once_attack({7: 0})
	await _once_attack({5: 0})
	await _once_attack({7: 0})
	await _once_attack({9: 0})
	await _once_attack({6: 0, 11: 0})
	await _once_attack({5: 0, 8: 0})
	await _once_attack({7: 0, 10: 0})
	await _once_attack({9: 0})
	await _once_attack({11: 0})
	await _once_attack({8: 0})
	await _once_attack({5: 0, 11: 0})
	await _once_attack({7: 0, 9: 0})
	await _once_attack({6: 0, 10: 0})
	await _once_attack({5: 0, 8: 0, 11: 0})
	
	LevelBus.chain_attack_end.emit() # 释放结束信号

# 单次攻击
# 传递结构
# Dictionary{xy: dir}
func _once_attack(chains: Dictionary) -> void:
	for pos: int in chains:
		var dir: int = chains[pos] # 获取方向
		if dir == 1:
			# LevelHelper._add_entity_at_map(_vertical(pos), LevelHelper.CHAIN, dir)
			pass
		else:
			LevelHelper._add_entity_at_map(_vertical(pos), LevelHelper.CHAIN, dir)
	await _pause() # 固定延迟

# 横
func _horizontal(_hor: int) -> Vector2i:
	return Vector2i.ONE

# 竖
func _vertical(ver: int) -> Vector2i:
	return Vector2i(ver ,boss_room.tile_map_y)

# 一般延迟
func _pause() -> void:
	await get_tree().create_timer(0.6).timeout
