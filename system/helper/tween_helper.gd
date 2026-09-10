class_name TweenHelper

# 补间辅助
# 一些封装

# 判定补间是否结束了
static func is_valid(tween: Tween) -> bool:
	return tween and tween.is_valid()

# 终止
static func kill(tween: Tween) -> void:
	if tween and tween.is_valid():
		tween.kill()

# 重置
static func reset(node: Node, tween: Tween) -> Tween:
	kill(tween) # 先丢弃旧的
	return node.create_tween()
