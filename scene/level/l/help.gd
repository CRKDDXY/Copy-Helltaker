class_name HelpOrEnd extends Control

# 提示或者结束对话界面

@onready var backcolor: ColorRect = $BackColor # 纯色背景板

@onready var dialogue_back: TextureRect = $DialogueBack # 对话背景板
var shader: ShaderMaterial

# 左右下角的装饰
@onready var left: TextureRect = $Left
@onready var right: TextureRect = $Right

@onready var side_image: SideImage = $SideImage # 立绘
@onready var text_content: TextContent = $TextContent # 对话部分

@onready var down_tips: HBoxContainer = $TextTips # 提示语

var this_c: Array[CcData] # 本次对话的数据
var state_helper: bool = false # 状态辅助
var _tween: Tween # 通用补间

func _ready() -> void:
	shader = dialogue_back.material # 获取背景板的shader

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_action_pressed("ui_accept"):
			_next_c(this_c.pop_front())

# 下一句对话
func _next_c(c: CcData) -> void:
	if LevelManager.game_state == LevelManager.GAME_STATE.DIALOGUE:
		if c:
			text_content._update_size_and_sentence(c) # 二次调用 但是本场景上也要留接口
		else:
			# 穿了个空的 结束对话部分 -> 这里有特殊条件
			if state_helper:
				_end()

func _normal(cs: Array[CcData]) -> void:
	if LevelManager.game_state == LevelManager.GAME_STATE.DIALOGUE: # 防止多次
		return
	state_helper = true
	LevelManager.game_state = LevelManager.GAME_STATE.DIALOGUE # 设置状态
	this_c = cs.duplicate(true) # 储存本次对话的数据 深拷贝一个 提示一局可以用多次
	side_image.modulate.a = 1.0
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(left, "position", Vector2(-241.0, 589.0), 0.25)
	_tween.parallel().tween_property(right, "position", Vector2(1196.0, 589.0), 0.25)
	_tween.parallel().tween_property(backcolor, "color:a", 1.0, 0.25)
	_tween.parallel().tween_method(_dialogue_shader_set, 0.0, 1.0, 0.3).set_ease(Tween.EASE_OUT) # 比左右装饰略慢
	_tween.parallel().tween_callback(_next_c.bind(this_c.pop_front())).set_delay(0.25) # 设置一个小延迟
	_tween.parallel().tween_callback(text_content.show).set_delay(0.3) # 稍微比立绘慢一丢丢 -> 这里会丢失一点点对话的补间
	await _tween.finished
	down_tips.modulate.a = 0.0

# 帮助对话结束 或者 关卡以成功的方式结束
func _end() -> void:
	state_helper = false
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(left, "position", Vector2(0.0, 262.16), 0.25)
	_tween.parallel().tween_property(right, "position", Vector2(955.16, 262.16), 0.25)
	_tween.parallel().tween_property(backcolor, "color:a", 0.0, 0.25)
	_tween.parallel().tween_method(_dialogue_shader_set, 1.0, 0.0, 0.3).set_ease(Tween.EASE_OUT) # 比左右装饰略慢
	_tween.parallel().tween_property(side_image, "modulate:a", 0.0, 0.125)
	_tween.parallel().tween_callback(text_content.hide).set_delay(0.1)
	_tween.parallel().tween_callback(func(): down_tips.modulate.a = 1.0).set_delay(0.3) # 下方文本显示
	await _tween.finished
	_next_c(preload("res://resource/cc_data/menu/return_from_level/pp.tres"))
	LevelManager._set_game_state(LevelManager.GAME_STATE.NORMAL) # 恢复为正常状态

# 背景板画面大小控制
func _dialogue_shader_set(value: float) -> void:
	shader.set_shader_parameter("reveal", value)
