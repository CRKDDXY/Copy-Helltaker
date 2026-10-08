class_name HelpOrEnd extends Control

# 提示或者结束对话界面

@onready var step_number: Label = $Left/StepNumber # 剩余步数
var _step_tween: Tween # 单独用一个补间

@onready var level_tag: Label = $Right/LevelTag # 关卡罗马数字

@onready var backcolor: ColorRect = $BackColor # 纯色背景板

@onready var dialogue_back: TextureRect = $DialogueBack # 对话背景板
var shader: ShaderMaterial

# 左右下角的装饰
@onready var left: TextureRect = $Left
@onready var right: TextureRect = $Right

@onready var side_image: SideImage = $SideImage # 立绘
@onready var text_content: TextContent = $TextContent # 对话部分

@onready var down_tips: HBoxContainer = $TextTips # 提示语

# 状态位
enum Answer{
	NULL, # 0
	SUCCESS, # 1
	ERROR # 2
}
var state: Answer = Answer.NULL # 选项后的状态 -> 触发选项后一般是死了或者结束 会向特殊状态跳转

var this_c: Array[CcData] # 本次对话的数据
var _dialogue_active: bool = false # 状态辅助
var _is_form_demon: bool = false # 对话的来源 - 只有来自最终对象才可以触发结束 避免help部分的分支选项跳向结束
var _tween: Tween # 通用补间

var puzzle: int = -1 # 彩蛋编号

const PH_DATA: CcData = preload("res://resource/cc_data/menu/return_from_level/pp.tres") # 占位对话数据

func _ready() -> void:
	
	dialogue_back.material = dialogue_back.material.duplicate(true) # 深拷贝一次 让资源单一化 防止重置场景吃到之前的设置
	shader = dialogue_back.material # 获取背景板的shader
	
	LevelManager.help = self
	
	CcBus.help_content_additional.connect(_content_additional) # 内容追加/附加 - 类似于给分支用的一个接口
	CcBus.help_bus.connect(_normal) # 对外的信号调用
	CcBus.change_dialogueback.connect(func(image: Texture): dialogue_back.texture = image) # 切换对话背景图
	CcBus.help_next_c.connect(_next_c)
	
	CcBus.use_this_next_c.connect(func(): _next_c(this_c.pop_front())) # 对外调用下一句对话

# 关卡内控制下一句的
func _input(event: InputEvent) -> void:
	if LevelManager._is_in_state(LevelManager.GAME_STATE.DIALOGUE) == false or LevelManager.spe_playing: # 首先判定全局状态是否在对话中
		return
	if event is InputEventKey:
		if event.is_action_pressed("ui_accept"):
			if text_content._in_selete() == false: # 保证在对话状态内 -> 增加对对话选项的判定
				_next_c(this_c.pop_front())
			else: # 给与选项一次接收输入的机会 -> 这里会返回一个全局标志位
				LevelManager._selete_answer_judge(self, text_content._get_selete_index()) # -> 进去过后会修改 state
				_next_c(this_c.pop_front())

# 选项过后对标志位的修改
func _set_state(answer: bool) -> void:
	if answer:
		state = Answer.SUCCESS
	else:
		state = Answer.ERROR

# 下一句对话
func _next_c(c: CcData) -> void:
	if c: # 其次判定是否带有数据
		if state == Answer.SUCCESS and c.error: # 成功状态 但是 是错误结局的
			_next_c(this_c.pop_front())
			return
		elif state == Answer.ERROR and c.success: # 错误状态 但是 是成功结局的
			_next_c(this_c.pop_front())
			return
		if _is_form_demon: # 对该方法进行特定条件的传递 避免help部分出现success的动画
			text_content._update_size_and_sentence(c, state) # 二次调用 但是本场景上也要留接口
		else:
			text_content._update_size_and_sentence(c, 0) # 
	else: # 为空
		# 穿了个空的 结束对话部分 -> 这里有特殊条件判定 也就是最后一句话过后
		if _dialogue_active:
			_dialogue_active = false
			if state == Answer.ERROR:
				LevelBus.bad_end.emit(LevelManager._get_bad_end_tip()) # 调死亡演绎
			else:
				if LevelManager.level_index == 9:
					_spc_scene_jump()
					return
				elif LevelManager.level_index == 10:
					SceneHelper._reto_level(11)
					return
				elif LevelManager.level_index == 11 and LevelManager.level_11_end:
					SceneHelper._to_credits()
					return
				elif LevelManager.level_index == 102:
					SceneHelper._to_credits()
					return
				# 成功部分 -> 这里直接全局状态为最终状态 阻止后续输入直到关卡跳转重置
				await _end()
				if state == Answer.SUCCESS and _is_form_demon:
					LevelBus.true_end.emit() # 调用最后成功的演绎效果

func _normal(cs: Array[CcData], from_type: bool = true) -> void:
	if LevelManager.game_state == LevelManager.GAME_STATE.DIALOGUE: # 防止多次
		return
	state = Answer.NULL # 因为help部分引用了对状态的设置 所以每次新对话重置状态 放置状态遗留
	_is_form_demon = from_type # 默认来自最终对象
	# print_stack() # 调用栈测试
	_dialogue_active = true # 进入对话状态
	LevelManager.game_state = LevelManager.GAME_STATE.DIALOGUE # 设置状态
	this_c = cs.duplicate(true) # 储存本次对话的数据 深拷贝一个 提示一局可以用多次
	side_image.modulate.a = 1.0
	# 对第一条特殊处理 - 补丁
	if cs.size() != 0 and cs[0].dialogue_back != null:
		CcBus.change_dialogueback.emit(cs[0].dialogue_back)
	# 对话展开
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(left, "position", Vector2(-241.0, 589.0), 0.25).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(right, "position", Vector2(1196.0, 589.0), 0.25).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(backcolor, "color:a", 1.0, 0.25)
	_tween.parallel().tween_method(_dialogue_shader_set, 0.0, 1.0, 0.3).set_ease(Tween.EASE_OUT) # 比左右装饰略慢
	_tween.parallel().tween_callback(_next_c.bind(this_c.pop_front())).set_delay(0.25) # 设置一个小延迟
	_tween.parallel().tween_callback(text_content.show).set_delay(0.3) # 稍微比立绘慢一丢丢 -> 这里会丢失一点点对话的补间
	await _tween.finished
	down_tips.modulate.a = 0.0

# 帮助对话结束 或者 关卡以成功的方式结束
func _end() -> void:
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(left, "position", Vector2(0.0, 262.16), 0.25).set_ease(Tween.EASE_IN)
	_tween.parallel().tween_property(right, "position", Vector2(955.16, 262.16), 0.25).set_ease(Tween.EASE_IN)
	_tween.parallel().tween_property(backcolor, "color:a", 0.0, 0.25)
	_tween.parallel().tween_method(_dialogue_shader_set, 1.0, 0.0, 0.3).set_ease(Tween.EASE_OUT) # 比左右装饰略慢
	_tween.parallel().tween_property(side_image, "modulate:a", 0.0, 0.125)
	_tween.parallel().tween_callback(text_content.hide).set_delay(0.1)
	_tween.parallel().tween_callback(func(): down_tips.modulate.a = 1.0).set_delay(0.3) # 下方文本显示
	await _tween.finished # 此等待触发说明对话部分收起结束
	_next_c(PH_DATA) # 占位数据
	LevelManager._set_game_state(LevelManager.GAME_STATE.NORMAL) # 恢复为正常状态
	CcBus.help_ended.emit(puzzle) # 特殊占位情况

# 背景板画面大小控制
func _dialogue_shader_set(value: float) -> void:
	shader.set_shader_parameter("reveal", value)

# 修改编号 每个关卡一次性的
func _set_level_tag(tag: String) -> void:
	level_tag.text = tag

# 修改剩余步数 传递一下本次花费的步数
# 移动过后至少保留为 0
func _set_step(step: int, cost: int) -> void:
	if step > 0:
		step_number.text = str(step)
	else:
		step_number.text = "X" # 这是等于 0
	_step_tween = TweenHelper.reset(self, _step_tween)
	_step_tween.tween_property(step_number, "scale", Vector2.ONE * 1.2, 0.1)
	step_number.modulate = Color(1.0, 1.0, 1.0, 1.0) # 如果有设置颜色的情况先重置
	if cost > 1:
		_step_tween.parallel().tween_property(step_number, "modulate", Color(0.956, 0.225, 0.0, 1.0), 0.1)
	_step_tween.tween_property(step_number, "scale", Vector2.ONE, 0.1)
	if cost > 1:
		_step_tween.parallel().tween_property(step_number, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.1)

# 内容附加
func _content_additional(c :CcData) -> void:
	this_c.append(c) # 向末尾附加

# 对话结束的特殊处理部分 - 场景连锁
func _spc_scene_jump() -> void:
	if LevelManager.level_index == 9:
		match LevelManager.child_level_index:
			1: SceneManager.change_scene_async("res://scene/level/l/level9/boss_room/boss_room_1.tscn", true)
			2: SceneManager.change_scene_async("res://scene/level/l/level9/boss_room/boss_room_2.tscn", true)
			3: SceneManager.change_scene_async("res://scene/level/l/level9/boss_room/boss_room_3.tscn", true)
