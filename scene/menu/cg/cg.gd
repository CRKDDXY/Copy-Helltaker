class_name CG extends Control

# CG出场控制器

@onready var back: ColorRect = $ColorRect # 底图
@onready var cg: TextureRect = $TextureRect # cg图

var _tween: Tween

# 接口提炼
func _processor(cg_image: Texture, cg_back: bool) -> void:
	if cg_image != null:
		_appear(cg_image, cg_back) # 显示
	else:
		# hide()
		pass

# cg出现
func _appear(cg_image: Texture, cg_back: bool) -> void:
	show()
	cg.texture = cg_image # 设置图片
	if cg_back:
		back.rotation_degrees = -2
	else:
		back.rotation_degrees = 2
	_tween = TweenHelper.reset(self, _tween)
	back.color.a = 0.5 # 半透明
	back.scale = Vector2.ONE * 0.5 # 以及缩放
	cg.modulate.a = 0.0 # 完全透明 - > 无缩放
	_tween.tween_property(back, "color:a", 1.0, 0.1)
	_tween.parallel().tween_property(back, "scale", Vector2.ONE * 1.045, 0.1)
	_tween.parallel().tween_property(cg, "modulate:a", 1.0, 0.1).set_delay(0.05)
	_tween.tween_property(back, "scale", Vector2.ONE, 0.1)
