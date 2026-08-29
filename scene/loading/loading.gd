extends CanvasLayer

# 加载跳转界面

# 非满屏 需要加偏移
@export var _in: Array[Texture]
var _in_past_pos: Vector2 # 上一次的位置
var _in_pos: Array[Vector2] = [
	Vector2(0, 279.0),
	Vector2(0, 194.0),
	Vector2(0, 110.0),
	Vector2(0, 25.0)
]
@export var _out: Array[Texture]
var _out_pos: Array[Vector2] = [
	Vector2(0, 60.0),
	Vector2(0, 160.0),
	Vector2(0, 291.0)
]

# 满屏
@export var _full: Array[Texture] # 进入加载
@export var _out_full: Array[Texture] # 保持 -> 退出

@onready var image: TextureRect = $TextureRect # 纹理

var _tween: Tween

# 进入加载
func _in_loading() -> void:
	# 非满屏素材 -> 此处做的硬编码处理
	_in_past_pos = Vector2(0, 439.0) # 初始
	# 非满图
	for i in range(_in.size()):
		_tween = TweenHelper.reset(self, _tween)
		image.texture = _in[i] # 切图
		_tween.tween_method(_image_pos_change, _in_past_pos, _in_pos[i], 0.04)
		await _tween.finished
		_in_past_pos = _in_pos[i]
	# 满图
	image.position = Vector2.ZERO # 归位
	for i in range(_full.size()):
		image.texture = _full[i]
		await get_tree().create_timer(0.04).timeout
	_out_loading()

# 结束加载
func _out_loading() -> void:
	# 满图
	image.position = Vector2.ZERO # 这里归位防出错 和 测试
	for i in range(_out_full.size()):
		image.texture = _out_full[i]
		await get_tree().create_timer(0.04).timeout
	# 非满图
	_in_past_pos = Vector2.ZERO # 初始
	for i in range(_out.size()):
		_tween = TweenHelper.reset(self, _tween)
		_tween.tween_method(_image_pos_change, _in_past_pos, _out_pos[i], 0.03)
		await _tween.finished
		image.texture = _out[i] # 结束后切图
		_in_past_pos = _out_pos[i]
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_method(_image_pos_change, _in_past_pos, Vector2(0, 720.0), 0.03)

# 位置修改
func _image_pos_change(pos: Vector2) -> void:
	image.position = pos
