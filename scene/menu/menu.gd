extends Control

# 菜单页面

@export var new_game_ccdata: Array[CcData] = [] # 进入新游戏的叙事

@onready var background: Control = $Background # 背景
@onready var _up: ColorRect = $Background/Up
@onready var _dwon: ColorRect = $Background/Down

@onready var cg: CG = $TextContent/Cg # cg

@onready var _name: Label = $TextContent/VBoxContainer/Name # 说话者名称
@onready var _content: Label = $TextContent/VBoxContainer/TalkContent # 说话内容
@onready var selete_buttons: SeleteButtons = $TextContent/VBoxContainer/SeleteButtons # 选项
@onready var level_selete: LevelSelete = $TextContent/VBoxContainer/LevelSelete # 关卡选项
@onready var anima_tip: Control = $TextContent/VBoxContainer/AnimaTip # 对话提示标

var _tween: Tween # 通用补间
var _this_time_content: Array[CcData] # 本次对话 -> 判定空格后是对话内容还是选项
var _in_selete: bool = false # 是否正在等待选择中
var _in_level: bool = false # 是否正在选择关卡中
var _in_new_game: bool = false # 是否正在进入新游戏
var _quit: bool = false # 退出游戏前的对话

# 组件演出中也不接受输入
var _ui_pfing: bool = false

var _this_menu_end: bool = false # 此菜单结束

# 一些'神奇'的硬编码
func _ready() -> void:
	LevelBus.choose_level_first.connect(_selete_choosed) # 选择了关卡1
	_in_game()
	if ProgressManager.first_entered_game:
		_this_time_content = [preload("res://resource/cc_data/menu/first_entered_game/first_entered_game.tres")]
	else:
		_this_time_content = [
			preload("res://resource/cc_data/menu/return_from_level/return_from_level.tres"),
			preload("res://resource/cc_data/menu/return_from_level/pp.tres")
		]
		_normal_talk()
		await get_tree().create_timer(0.3, false).timeout
		_normal_talk()
	CcBus.anima_tip_show.emit()
	SoundBus.sound.emit(SoundManager.MENU) # 播放背景音效

# 进入游戏的时候 -> 拉开帷幕
func _in_game() -> void:
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(_up, "position", Vector2(0, -609.0), 0.3)
	_tween.parallel().tween_property(_dwon, "position", Vector2(0, 116.0), 0.3)

# 主页面判定提供确认
func _input(event: InputEvent) -> void:
	if _this_menu_end or _ui_pfing: # 不再接收输入
		return
	if event is InputEventKey:
		if event.is_action_pressed("ui_accept"):
			if _in_new_game: # 开启新的游戏
				_into_new_game()
				return
			if _in_level: # 选择关卡
				return
			if _in_selete: # 正在等待选项
				_selete_choosed()
				return
			# 对话判定
			if ProgressManager.first_entered_game: 
				_first_entered_game()
			else:
				_normal_talk()
		elif event.is_action_pressed("ui_cancel"): # 回退
			if _in_level:
				level_selete.hide()
				_into_selete()
				return

# 刷新对话内容
func _update_size_and_sentence(cc: CcData) -> void:
	CcBus.talker_name_change.emit(cc.talker_name)
	CcBus.next_sentence.emit(cc.content)
	if cc.hide_back:
		background.hide()
	if cc.is_appear:
		SideImageBus.side_image_appear.emit(cc.side_image)
	else:
		SideImageBus.side_image_change.emit(cc.side_image)
	if cc.side_image == null:
		SideImageBus.side_image_hide.emit()
	if cc.cg_image != null:
		cg.show()
		cg._appear(cc.cg_image, cc.cg_back) # 显示
	else:
		cg.hide()

# 首次进入游戏
func _first_entered_game() -> void:
	ProgressManager.first_entered_game = false
	_update_size_and_sentence(_this_time_content.pop_back())

# 正常对话部分 - 对话结尾会跳出选项栏
func _normal_talk() -> void:
	if _this_time_content.size() == 0:
		if _quit: # 退出游戏的标志位
			get_tree().quit()
			return
		_into_selete()
	else:
		if _quit:
			selete_buttons.hide()
		_update_size_and_sentence(_this_time_content.pop_back())

# 展示功能选项按钮
func _into_selete() -> void:
	_ui_pfing = true # 演出中
	_name.show()
	_content.show()
	selete_buttons.show()
	anima_tip.show()
	# 要对选项进行初始化
	selete_buttons._init_config(3, ["新游戏","选择章节","退出游戏"])
	_in_selete = true
	_in_level = false # 保证只在其中一个状态
	CcBus.next_sentence.emit("\n\n\n\n\n\n\n\n\n\n")
	selete_buttons.offset_transform_position = Vector2.ZERO
	selete_buttons.show()
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(selete_buttons, "offset_transform_position", Vector2(0, -280), 0.2)
	_tween.tween_callback(func(): selete_buttons._button_update(0)).set_delay(0.05)
	await _tween.finished
	_ui_pfing = false

# 开始新的游戏
func _into_new_game() -> void:
	if _this_time_content.size() != 0:
		_update_size_and_sentence(_this_time_content.pop_front())
	else:
		_this_menu_end = true
		SceneHelper._reto_level(1) # 向关卡1跳转

# 选择了某个选项
func _selete_choosed() -> void:
	var index: int = selete_buttons.index
	if _in_level:
		index = 0
	match index:
		0: # 进入新游戏 -> 单向一次性的
			_this_time_content = new_game_ccdata # 对话数据类
			_in_new_game = true
			_in_level = false
			# 注意此处一坨
			_name.show()
			_content.show()
			selete_buttons.hide() # 选项条隐藏掉
			anima_tip.show() # 对话提示开启
			level_selete.hide() # 关卡选择关闭
			_into_new_game() # 直接向对话跳转
		1: # 选择章节
			# 前面的都需要hide掉 防止占位
			_name.hide()
			_content.hide()
			selete_buttons.hide()
			anima_tip.hide()
			level_selete._reset() # 重置到选中第一个
			level_selete.offset_transform_position = Vector2(0, 200)
			level_selete.show() # 显示关卡选项条
			_tween = TweenHelper.reset(self, _tween)
			_tween.tween_property(level_selete, "offset_transform_position", Vector2(0, 10), 0.15)
			_in_selete = false
			_in_level = true
			await _tween.finished
			level_selete._working = true
		2: # 退出游戏
			_this_time_content.append(preload("res://resource/cc_data/menu/quit_game/quit_game.tres"))
			_in_selete = false
			_quit = true
			_normal_talk() # 直接向对话跳转
