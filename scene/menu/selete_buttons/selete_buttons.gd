class_name SeleteButtons extends VBoxContainer

# 选项列表

var _working: bool = false # 是否正在工作/显隐
var _total: int = 2 # 默认三个选项
var index: int = 0 # 当前选中的下标

var _tween: Tween

# 不考虑后续迭代 此处不做资源映射表
const SELETE: Texture = preload("res://asset/helltaker/texture/ui/selete_button/button0003.png")
const UN_SELETE: Texture = preload("res://asset/helltaker/texture/ui/selete_button/button0004.png")

# 通用配置接口 -> 主要是初始文本内容
func _init_config(show_size: int, content: Array[String]) -> void:
	for i in get_child_count():
		if i < show_size: # 这部分进行重置
			var selete: Label = get_child(i)
			selete.text = content[i]
			selete.show()
			_un_selete(i) # 重置该部分
		else:
			get_child(i).hide()
	index = 0 # 重置选中的下标
	_working = true
	_total = content.size() - 1 # 这里注意减1

func _input(event: InputEvent) -> void:
	if _working == false:
		return
	elif LevelManager._is_in_state(LevelManager.GAME_STATE.DIALOGUE) == false:
		return
	# 吃上下
	if event is InputEventKey:
		if event.is_action_pressed("ui_up"):
			_button_update(-1)
		elif event.is_action_pressed("ui_down"):
			_button_update(1)

func _button_update(dir: int) -> void:
	var old_selete: TextureRect = _un_selete(index) # 重置旧的
	# 新下标 循环来的
	index += dir
	if index < 0:
		index = _total
	elif index > _total:
		index = 0
	var new_tag: Label = get_child(index)
	var new_selete: TextureRect = new_tag.get_node("Button") # 旧下标一定是合规的
	new_tag.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	new_selete.self_modulate = Color(0.902, 0.302, 0.318)
	new_selete.texture = SELETE
	# 大小有一定渐变效果
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(old_selete, "scale", Vector2.ONE, 0.1)
	_tween.parallel().tween_property(new_selete, "scale", Vector2.ONE * 1.06, 0.1)

# 重置某条选项
func _un_selete(i: int) -> TextureRect:
	var old_tag: Label = get_child(i) # 旧标签
	var old_selete: TextureRect = old_tag.get_node("Button") # 旧下标一定是合规的
	old_tag.add_theme_color_override("font_color", Color(0.62, 0.541, 0.584, 1.0))
	old_selete.self_modulate = Color(0.396, 0.239, 0.282)
	old_selete.texture = UN_SELETE
	old_selete.scale = Vector2.ONE
	return old_selete
