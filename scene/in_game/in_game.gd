extends CanvasLayer

# 衔接进游戏的Logo部分

@onready var background: TextureRect = $Background
@onready var logo: Control = $CenterPoint

var _tween: Tween

# 入场显示logo
func _ready() -> void:
	logo.modulate.a = 1.0
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(logo, "modulate:a", 0.0, 1)
	_tween.parallel().tween_property(background, "scale", Vector2.ONE * 1.03, 0.8).set_delay(0.4)
	_tween.tween_interval(0.2) # 最后等待1秒
	await _tween.finished
	SceneManager.change_scene_async("res://scene/menu/menu.tscn") # 向菜单页跳转 其实也不算菜单页 都是通用的
