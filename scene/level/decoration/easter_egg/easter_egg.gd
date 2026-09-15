class_name EasterEgg extends Obstacle

# 彩蛋对象

@onready var puzzle: TextureRect = $TextureRect

var type: int = 0 # 三个彩蛋由0至2
var _tween: Tween # 用于上下移动的补间

func _handle(_dir: Vector2, __tween: Tween) -> void:
	pass

func _ready() -> void:
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(puzzle, "position", Vector2(0, -16), 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(puzzle, "position", Vector2(0, 0), 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.set_loops()
