extends Control

# 同级节点的
@export var anima: AnimatedSprite2D # 恶魔本体的动画
@export var love_sign: Sprite2D # 上下浮动的爱心

func _ready() -> void:
	LevelBus.true_end.connect(_start)

# 开始演绎
func _start() -> void:
	love_sign.hide()
