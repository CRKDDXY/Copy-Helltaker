extends Node

# 补间辅助

# 终止
func kill(tween: Tween) -> void:
	if tween and tween.is_valid():
		tween.kill()

# 重置
func reset(node: Node, tween: Tween) -> Tween:
	kill(tween) # 先丢弃旧的
	return node.create_tween()
