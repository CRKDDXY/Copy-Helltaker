extends Control

# 演绎场景 level_9.1
# 纯演绎 不包含其他玩家的操作

@export var cs: Array[CcData]

@onready var help: HelpOrEnd = $Help
@onready var dialogue_back: TextureRect = $Help/DialogueBack

@onready var light_back: TextureRect = $Help/DialogueBack/TrueBack/LightBack

@onready var left_hand: AnimatedSprite2D = %LeftHand
@onready var left_loader: PathFollow2D = %LeftLoader

@onready var right_hand: AnimatedSprite2D = %RightHand
@onready var right_loader: PathFollow2D = %RightLoader

var _tween: Tween

func _ready() -> void:
	# 关卡信息
	LevelManager.level_index = 9
	LevelManager.child_level_index = 1
	
	# 演绎辅助信号
	LevelBus.dialogue_back_appear.connect(_dialogue_back_appear)
	LevelBus.jud_put_hand.connect(_jud_put_hand)
	
	
	# 初始后直接开始演绎
	help._normal(cs)

# 背景板出现
func _dialogue_back_appear() -> void:
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(dialogue_back, "modulate:a", 1.0, 0.4)

func _jud_put_hand() -> void:
	LevelManager.spe_playing = true # K的动画部分 禁用空格跳过
	
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(light_back, "modulate:a", 1.0, 0.4)
	_tween.tween_property(light_back, "modulate:a", 0.0, 0.4)
	
	_tween.tween_interval(0.5) # 等待1s
	
	# 左手
	_tween.tween_method(_set_loader.bind(left_loader, left_hand),0.0, 0.6082, 0.25).set_ease(Tween.EASE_IN_OUT)
	_tween.parallel().tween_property(left_hand, "scale", Vector2.ONE * 0.54, 0.25).set_ease(Tween.EASE_IN_OUT)
	_tween.parallel().tween_property(left_hand, "rotation_degrees", -10, 0.25).set_ease(Tween.EASE_IN_OUT)
	# 右手
	_tween.parallel().tween_method(_set_loader.bind(right_loader, right_hand),0.0, 0.6161, 0.25).set_ease(Tween.EASE_IN_OUT)
	_tween.parallel().tween_property(right_hand, "scale", Vector2.ONE * 0.52, 0.25).set_ease(Tween.EASE_IN_OUT)
	_tween.parallel().tween_property(right_hand, "rotation_degrees", 10.0, 0.25).set_ease(Tween.EASE_IN_OUT)

	_tween.tween_interval(0.3) # 稍做停顿再握拳
	
	_tween.tween_callback(func(): left_hand.play("change"))
	_tween.parallel().tween_method(_set_loader.bind(left_loader, left_hand), 0.6082, 0.6917, 0.25).set_ease(Tween.EASE_IN_OUT)
	_tween.parallel().tween_property(left_hand, "scale", Vector2.ONE * 0.45, 0.25).set_ease(Tween.EASE_IN_OUT)
	_tween.parallel().tween_property(left_hand, "rotation_degrees", 12, 0.25).set_ease(Tween.EASE_IN_OUT)
	
	_tween.parallel().tween_callback(func(): right_hand.play("change"))
	_tween.parallel().tween_method(_set_loader.bind(right_loader, right_hand), 0.6161, 0.6966, 0.25).set_ease(Tween.EASE_IN_OUT)
	_tween.parallel().tween_property(right_hand, "scale", Vector2.ONE * 0.45, 0.25).set_ease(Tween.EASE_IN_OUT)
	_tween.parallel().tween_property(right_hand, "rotation_degrees", 0.0, 0.25).set_ease(Tween.EASE_IN_OUT)
	
	_tween.tween_interval(0.2) # 握拳完毕简单停顿
	
	# 手部向下锤
	_tween.tween_method(_set_loader.bind(left_loader, left_hand), 0.6917, 1.0, 0.1).set_ease(Tween.EASE_IN_OUT)
	_tween.parallel().tween_property(left_hand, "scale", Vector2.ONE * 0.9, 0.1).set_ease(Tween.EASE_IN_OUT)
	_tween.parallel().tween_property(left_hand, "rotation_degrees", -17.0, 0.1).set_ease(Tween.EASE_IN_OUT)
	
	_tween.parallel().tween_method(_set_loader.bind(right_loader, right_hand), 0.6966, 1.0, 0.1).set_ease(Tween.EASE_IN_OUT)
	_tween.parallel().tween_property(right_hand, "scale", Vector2.ONE * 1.05, 0.1).set_ease(Tween.EASE_IN_OUT)
	_tween.parallel().tween_property(right_hand, "rotation_degrees", 23, 0.1).set_ease(Tween.EASE_IN_OUT)
	
	_tween.parallel().tween_callback(
		func():
			left_hand.hide()
			right_hand.hide()
			$Help/HeadIcon.show()
	).set_delay(0.1) # 手部移动结束就立刻隐藏
	
	_tween.parallel().tween_property(%TrueBack, "position", Vector2(-13.0, -297.0), 0.15) # 背景板移动
	
	_tween.parallel().tween_callback(
		func():
			$Help/HeadIcon.hide()
			$Help/Appear.show()
			$Help/Appear.play("default")
	).set_delay(0.105) # 此处额外多几秒大概就是几帧左右的时间用于显示放大的部分
	
	_tween.parallel().tween_callback(
		func():
			_init_metrail(%Chain1)
			_init_metrail(%Chain2)
			_init_metrail(%Chain3)
			_init_metrail(%Chain4)
			_init_metrail(%Chain5)
			_init_metrail(%Chain6)
			
			%Chain3.show()
			var _chain_tween: Tween = null
			_chain_tween = TweenHelper.reset(self, _chain_tween)
			
			# 内部两条
			_chain_tween.tween_property(%Chain3, "position", Vector2(-12.0, -606.0), 0.4).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
			_chain_tween.parallel().tween_method(_set_white.bind(%Chain3), 1.0, 0.0, 0.4)
			_chain_tween.parallel().tween_callback(func(): %Chain6.show())
			_chain_tween.parallel().tween_property(%Chain6, "position", Vector2(700.0, -606.0), 0.4).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
			_chain_tween.parallel().tween_method(_set_white.bind(%Chain6), 1.0, 0.0, 0.4)
			
			# 中部两条
			_chain_tween.parallel().tween_callback(func(): %Chain2.show()).set_delay(0.1)
			_chain_tween.parallel().tween_property(%Chain2, "position", Vector2(199.0, -141.0), 0.4).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT).set_delay(0.1)
			_chain_tween.parallel().tween_method(_set_white.bind(%Chain2), 1.0, 0.0, 0.4).set_delay(0.1)
			_chain_tween.parallel().tween_callback(func(): %Chain5.show()).set_delay(0.1)
			_chain_tween.parallel().tween_property(%Chain5, "position", Vector2(946.0, -446.0), 0.4).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT).set_delay(0.1)
			_chain_tween.parallel().tween_method(_set_white.bind(%Chain5), 1.0, 0.0, 0.4).set_delay(0.1)
			
			# 外部两条
			_chain_tween.parallel().tween_callback(func(): 
				%Chain1.show()
				CcBus.use_this_next_c.emit()
			).set_delay(0.2)
			_chain_tween.parallel().tween_property(%Chain1, "position", Vector2(156.0, -105.0), 0.4).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT).set_delay(0.2)
			_chain_tween.parallel().tween_method(_set_white.bind(%Chain1), 1.0, 0.0, 0.4).set_delay(0.2)
			_chain_tween.parallel().tween_callback(func(): %Chain4.show()).set_delay(0.2)
			_chain_tween.parallel().tween_property(%Chain4, "position", Vector2(956.0, 82.0), 0.4).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT).set_delay(0.2)
			_chain_tween.parallel().tween_method(_set_white.bind(%Chain4), 1.0, 0.0, 0.4).set_delay(0.2)
			
			await _chain_tween.finished
			
			LevelManager.spe_playing = false # 演绎结束 释放玩家控制权
			
	).set_delay(0.15)

# 设置位置
func _set_loader(value: float, loader: PathFollow2D, guest: AnimatedSprite2D) -> void:
	loader.progress_ratio = value
	guest.global_position= loader.global_position

# 初始化锁链的shader
func _init_metrail(chain: TextureRect) -> void:
	var shader: ShaderMaterial = chain.material.duplicate(true)
	chain.material = shader

# 设置颜色
func _set_white(value: float, goal: TextureRect) -> void:
	var shader: ShaderMaterial = goal.material
	shader.set_shader_parameter("white_blend", value)
