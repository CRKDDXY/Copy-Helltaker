extends Control

# 立绘控制节点
# 出现 / 表情变化

@onready var image: TextureRect = $Image # 立绘本体
@onready var helper: TextureRect = $Image/Helper # 辅助切图者

# 出现
func _appear() -> void:
	pass

func _action_change() -> void:
	pass
