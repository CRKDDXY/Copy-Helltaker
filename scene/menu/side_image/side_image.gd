class_name SideImage extends Control

# 立绘控制节点
# 出现 / 表情变化

@onready var image: TextureRect = $Image # 立绘本体

var _fade: Tween # 位置 a值的补间
var base_pos: Vector2 # 基础位置

func _ready() -> void:
	# 记录中心初始位置
	base_pos = image.position
	SideImageBus.side_image_hide.connect(_hide) # 立绘消失
	SideImageBus.side_image_appear.connect(_appear) # 出场出场
	SideImageBus.side_image_change.connect(_change) # 立绘切换

# 隐藏 -> 这里设置的a值并非调用的hide
func _hide() -> void:
	# print("hide sideimage")
	image.modulate.a = 0.0

# 出现
func _appear(side_image: Texture) -> void:
	_a_change(0.0)
	image.texture = side_image
	_fade = TweenHelper.reset(self, _fade) # 停止并重置
	# 两端快 中间慢
	_fade.tween_method(_pos_change, base_pos + Vector2(150, 0), base_pos, 0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	_fade.parallel().tween_method(_a_change, 0.0, 1.0, 0.2).set_ease(Tween.EASE_IN)

# 切换
func _change(side_image: Texture) -> void:
	image.modulate.a = 1.0
	image.texture = side_image

# 位置
func _pos_change(pos: Vector2) -> void:
	image.position = pos

# a值
func _a_change(a_value: float) -> void:
	image.modulate.a = a_value
