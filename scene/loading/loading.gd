extends CanvasLayer

# 加载跳转界面

# 满屏
@export var _in_full: Array[Texture] # 进入加载
@export var _out_full: Array[Texture] # 保持 -> 退出

@onready var image: TextureRect = $TextureRect # 纹理
@onready var in_helper: TextureRect = $TextureRect/InHelper # 进入部分的辅助图
@onready var out_helper: TextureRect = $TextureRect/OutHelper # 退出部分的辅助图

var _tween: Tween

func _ready() -> void:
	$Button.pressed.connect(_in_loading)

# 进入加载
func _in_loading() -> void:
	out_helper.hide()
	in_helper.show()
	# 开始位移
	image.texture = _in_full[0]
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_method(_image_pos_change, Vector2(0, 840), Vector2.ZERO , 0.04 * 3)
	await _tween.finished
	in_helper.hide()
	for i in range(1, _in_full.size()):
		image.texture = _in_full[i]
		await get_tree().create_timer(0.04).timeout

# 结束加载
func _out_loading() -> void:
	# 满图
	image.position = Vector2.ZERO # 这里归位防出错 和 测试
	for i in range(_out_full.size()):
		image.texture = _out_full[i]
		await get_tree().create_timer(0.04).timeout
	# 非满图 -> 这里对图进行了一点适配上的修改
	out_helper.show()
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_method(_image_pos_change, Vector2.ZERO, Vector2(0, 740.0), 0.04 * 3)
	await _tween.finished
	out_helper.hide()

# 位置修改
func _image_pos_change(pos: Vector2) -> void:
	image.position = pos
