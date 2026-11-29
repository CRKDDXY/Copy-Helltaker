class_name PauseUi extends CanvasLayer

@onready var seletes: VBoxContainer = $ScaleControl/Selets

@onready var music_tip: Label = $ScaleControl/Selets/MusicTip
@onready var voice_tip: Label = $ScaleControl/Selets/VoiceTip

# 彩蛋纹理部分
@onready var egg1: TextureRect = $ScaleControl/Egg1
@onready var egg2: TextureRect = $ScaleControl/Egg2
@onready var egg3: TextureRect = $ScaleControl/Egg3

var index: int = 0

var music_index: int = 2 # 音乐
var voice_index: int = 3 # 音效
var sound_type: Array[String] = ["静音","低","中","高"] # 类别

# 状态不同颜色不同
const SELETE: Color = Color(0.902, 0.302, 0.318)
const UN_SELTE: Color = Color(0.396, 0.239, 0.282)
const SELETE_TEXT: Color = Color(1.0, 1.0, 1.0, 1.0)
const UN_SELETE_TEXT: Color = Color(0.714, 0.616, 0.651)

const PENTA1: Texture = preload("res://asset/helltaker/texture/ui/pause/ritCode0001.png")
const PENTA2: Texture = preload("res://asset/helltaker/texture/ui/pause/ritCode0002.png")
const PENTA3: Texture = preload("res://asset/helltaker/texture/ui/pause/ritCode0003.png")

func _ready() -> void:
	visibility_changed.connect(_active_change) # 显隐发生变化
	_init_easter_egg_texture() # 初始从存档中获取
	LevelBus.easter_egg_find.connect(_set_easter_egg_texture) # 接收信号带来的获取

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if visible:
			if event.is_action_pressed("ui_up"):
				_change(-1)
			elif event.is_action_pressed("ui_down"):
				_change(1)
			elif event.is_action_pressed("ui_left"):
				_change_value(-1)
			elif event.is_action_pressed("ui_right"):
				_change_value(1)
			elif event.is_action_pressed("ui_accept"): # 确认
				_ui_accept()
		if event.is_action_pressed("ui_cancel"): # 显隐修改
			# 死亡/跳关状态下不可以暂停
			if LevelManager._can_open_set():
				visible = !visible # 触发可视变化

# 初始获取
func _init_easter_egg_texture() -> void:
	var data: EasterEggFindData = ProgressManager.easter_egg_data
	for i in data.find.size():
		if data.find[i]:
			_set_easter_egg_texture(i)

# 根据彩蛋发现设置设置界面底部的点阵贴图
func _set_easter_egg_texture(type: int) -> void:
	match type:
		0: egg1.texture = PENTA1
		1: egg2.texture = PENTA2
		2: egg3.texture = PENTA3

# 找下一个正确的选项位置
# 在对话状态下不能选中 1 - 跳过本关
# 已经处于上帝模式中 该选项也不可选 不能重新设置
func _look_for_next_selete(dir: int) -> int:
	index += dir
	
	# 循环
	if index < 0:
		index = seletes.get_child_count() - 1
	elif index > seletes.get_child_count() - 1:
		index = 0
	
	# 布可选中部分
	if seletes.get_child(index) is HBoxContainer:
		if LevelManager.past_state == LevelManager.GAME_STATE.DIALOGUE and index == 1:
			return _look_for_next_selete(dir)
		elif LevelManager.level_index == 8 and index == 1: # 第八关只能走过去 特殊设置
			return _look_for_next_selete(dir)
		elif LevelManager.level_index == 9 and LevelManager.child_level_index != 0 and LevelManager.hero.invincible and index == 1:
			return _look_for_next_selete(dir)
		elif index == 1 and LevelManager.level_index == 11:
			return _look_for_next_selete(dir)
		return index
	else:
		return _look_for_next_selete(dir)

# 切换选中
func _change(dir: int, reset: bool = false) -> void:
	var old_index: int = index # 记录旧对象
	var old_selete: HBoxContainer = _release(index) # 释放旧的
	var new_selete: HBoxContainer # 新选中
	if reset:
		index = 0
		new_selete = _selete(0)
	else:
		new_selete = _selete(_look_for_next_selete(dir)) # 选中新的 -> 方法内会修改 index 所以先调用原本的index方法为先
	
	# 改为直接设置
	old_selete.add_theme_constant_override("separation", _get_un_selete_sep(old_index))
	new_selete.add_theme_constant_override("separation", _get_selete_sep(index))

# 选中
func _selete(new_index: int) -> HBoxContainer:
	var selete: HBoxContainer = seletes.get_child(new_index)
	for child in selete.get_children():
		if child is TextureRect:
			child.modulate = SELETE
		elif child is Label:
			child.modulate = SELETE_TEXT
	if new_index == 2:
		music_tip.modulate = SELETE_TEXT
	elif new_index == 4:
		voice_tip.modulate = SELETE_TEXT
	return selete

# 释放选中
func _release(old_index: int) -> HBoxContainer:
	var selete: HBoxContainer = seletes.get_child(old_index)
	for child in selete.get_children():
		if child is TextureRect:
			child.modulate = UN_SELTE
		elif child is Label:
			child.modulate = UN_SELETE_TEXT
	if old_index == 2:
		music_tip.modulate = UN_SELETE_TEXT
	elif old_index == 4:
		voice_tip.modulate = UN_SELETE_TEXT
	return selete

# 获取未选中时候的间距
func _get_un_selete_sep(_index: int) -> int:
	var sep: int = 0
	match _index:
		0: sep = -137
		1: sep = -167
		2: sep = -137
		4: sep = -137
		6: sep = -153
	return sep

# 获取选中时候的间距
func _get_selete_sep(_index: int) -> int:
	var sep: int = 0
	match _index:
		0: sep = -105
		1: sep = -135
		2: sep = -105
		4: sep = -105
		6: sep = -120
	return sep

# 下标循环
func _sound_loop(_index: int, dir: int) -> int:
	_index += dir
	if _index < 0:
		_index = 3
	elif _index == 4:
		_index = 0
	return _index

# 修改值 音乐/音效的
func _change_value(dir: int) -> void:
	match index:
		2: 
			music_index = _sound_loop(music_index, dir)
			music_tip.text = sound_type[music_index]
		4: 
			voice_index = _sound_loop(voice_index, dir)
			voice_tip.text = sound_type[voice_index]

# 空格确认
func _ui_accept() -> void:
	match index:
		0: hide()
		1: 
			# 开启上帝模式
			if LevelManager.level_index == 9 and LevelManager.child_level_index != 0:
				LevelManager.hero.invincible = true
				hide()
				return
			hide()
			LevelBus.level_pass.emit() # 跳过本关
		6: 
			hide() # 解除暂停
			SceneManager.change_scene_async("res://scene/menu/menu.tscn", true)

# 自身隐藏
func _active_change() -> void:
	if visible:
		# 重置选中选项1
		_change(0, true)
		LevelManager.call_deferred("_set_game_state", LevelManager.GAME_STATE.SET)
	else:
		LevelManager.call_deferred("_repast_game_state")
