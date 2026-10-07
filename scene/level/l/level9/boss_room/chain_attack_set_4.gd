extends ChainAttackSet

@export var judg_anima: AnimatedSprite2D # 出场的小人
@export var judgement: TextureRect # 摇摆的小人

var boss_room: BossRoom = null

var _tween: Tween # 循环部分

func _ready() -> void:
	LevelBus.chain_all_died.connect(
		func():
			TweenHelper.kill(_tween) # 停止末尾循环部分
			await get_tree().create_timer(4, false).timeout
			judg_anima.hide()
			judgement.show()
	)

func _start(room_node: Node) -> void:
	await get_tree().create_timer(1.5, false).timeout
	boss_room = room_node # 获取索引 -> 横向链条的实时取值
	
	# 开始
	await _once_attack({8: 0, 3: 1})
	await _once_attack({7: 0, 9: 0, 2: 1, 4: 1})
	_once_attack({5: 0, 11: 0, 1: 1})
	await _once_attack({5: 1})
	await _once_attack({5: 0, 8: 0, 1: 1})
	await _once_attack({6: 0, 9: 0, 4: 1})
	await _once_attack({8: 0, 11: 0, 4: 1})
	await _once_attack({5: 0, 11: 0})
	await _once_attack({6: 0, 10: 0})
	await _once_attack({7: 0, 9: 0})
	await _once_attack({8: 0})
	await _once_attack({7: 0, 9: 0})
	await _once_attack({6: 0, 10: 0})
	await _once_attack({5: 0, 11: 0})
	await _once_attack({5: 0, 11: 0})
	await _once_attack({6: 0, 10: 0})
	await _once_attack({7: 0, 9: 0})
	await _once_attack({8: 0})
	_once_attack({5: 0, 11: 0, 1: 1})
	await _once_attack({5: 1})
	await _once_attack({6: 0, 10: 0, 2: 1, 4: 1})
	await _once_attack({8: 0, 2: 1})
	await _once_attack({7: 0, 9: 0, 1: 1, 5: 1})
	await _once_attack({8: 0, 2: 1, 4: 1})
	await _once_attack({7: 0, 8: 0, 9: 0})
	_once_attack({5: 0, 11: 0, 1: 1})
	await _once_attack({5: 1})
	await _once_attack({5: 0, 6: 0, 10: 0, 11: 0, 3: 1})
	LevelBus.chain_attack_end.emit() # 释放信号
	await _once_attack({5: 0, 6: 0, 7: 0, 9: 0, 10: 0, 11: 0})
	_tween = TweenHelper.reset(self, _tween).set_loops()
	_tween.set_pause_mode(Tween.TWEEN_PAUSE_STOP) # tween在暂停的时候也暂停
	_tween.tween_callback(
		func():
			await _once_attack({5: 0, 11: 0})
			await _once_attack({0: 1, 4: 1})
			await _once_attack({0: 1, 3: 1, 6: 0, 10: 0})
			await _once_attack({1: 1, 4: 1, 7: 0, 9: 0})
	)
	_tween.tween_interval(3.0)

# 单次攻击
# 传递结构
# Dictionary{xy: dir}
func _once_attack(chains: Dictionary) -> void:
	for pos: int in chains:
		var dir: int = chains[pos] # 获取方向
		if dir == 1:
			
			LevelHelper._add_entity_at_map(_horizontal(pos), LevelHelper.CHAIN, dir)
		else:
			LevelHelper._add_entity_at_map(_vertical(pos), LevelHelper.CHAIN, dir)
	await _pause() # 固定延迟

# 横 -> 数字越大越向下
func _horizontal(hor: int) -> Vector2i:
	return Vector2i(8 ,hor + boss_room.tile_map_y) # y轴居中

# 竖
func _vertical(ver: int) -> Vector2i:
	return Vector2i(ver ,boss_room.tile_map_y)

# 一般延迟
func _pause() -> void:
	await get_tree().create_timer(0.6, false).timeout
