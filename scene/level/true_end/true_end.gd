extends Control

# 同级节点的
@export var anima: AnimatedSprite2D # 恶魔本体的动画
@export var love_sign: Sprite2D # 上下浮动的爱心

@onready var self_anima: AnimatedSprite2D = $AnimatedSprite2D

const START: Texture = preload("res://asset/helltaker/texture/particle0010.png") # 白色的星
const LOVE: Texture = preload("res://asset/helltaker/texture/particle0011.png") # 白色的爱心

var _tween: Tween
var white_shader: ShaderMaterial

func _ready() -> void:
	anima.material = anima.material.duplicate(true) # 每次调用通用shader都深拷贝去用
	white_shader = anima.material # 获取深拷贝后的shader对象
	LevelBus.true_end.connect(_start) # 成功演绎信号绑定
	self_anima.hide()

# 开始演绎
func _start() -> void:
	show() # 本体显示
	love_sign.hide() # 浮动的爱心图标隐藏
	self_anima.rotation_degrees = randf_range(0, 360) # 随机赋予一个角度
	# 先是星星靠近和本体变白
	_spawn_stars()
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_method(_gradually_white, 0.0, 1.0, 0.015 * 20 + 0.4) # 时间上保证需要比星星更慢
	_tween.tween_interval(0.2) # 显示白色短暂的时间
	await _tween.finished
	self_anima.show()
	self_anima.play("love")
	_spawn_loves_and_starts() # 同步释放爱心 这里很快
	anima.hide() # 恶魔本体隐藏
	await self_anima.animation_finished
	self_anima.hide()

# 放置向中心移动的星星
func _spawn_stars() -> void:
	for i in range(17):
		var l: Sprite2D = Sprite2D.new() # 这里用sp2d而不是texturerect可以避免后者对位置上的固定偏移 视角上来说移动更加笔直
		l.texture = START
		l.scale = Vector2.ZERO
		add_child(l)
		# 随机角度和半径
		var angle: float = randf_range(0, TAU)
		var radius: float = randf_range(80, 150)
		l.position = Vector2(cos(angle), sin(angle)) * radius
		var l_tween: Tween = create_tween()
		# 控制位置的
		l_tween.tween_property(l, "scale", Vector2.ONE * 1.5, 0.1)
		l_tween.parallel().tween_property(l, "position", Vector2.ZERO, 0.3)
		l_tween.parallel().tween_property(l, "scale", Vector2.ONE * 1.3, 0.15).set_delay(0.15) # 最后还要缩小
		l_tween.parallel().tween_callback(func(): l.queue_free()).set_delay(0.28) # 移动到位置后清除本体
		await get_tree().create_timer(randf_range(0.01, 0.015), false).timeout # 添加一个极短的时间差营造出星星远远不断而不是同时向中心移动

# 逐渐变白
func _gradually_white(value: float) -> void:
	white_shader.set_shader_parameter("white_blend", value)

# 播放的帧数变化
func _on_animated_sprite_2d_frame_changed() -> void:
	if self_anima.frame == 2: # 提前一个动画帧开始震动
		LevelBus.true_end_shake.emit()
	if self_anima.frame == 3:
		$Timer.start()
		Engine.time_scale = 0.3 # 设置游戏速率减速

# 接触慢速运行并且同时添加向四周发散的纹理效果
func _on_timer_timeout() -> void:
	Engine.time_scale = 1.0 # 设置游戏速率减速

# 此处逻辑与上面的逻辑相识但又有明显区别 所以不提炼方法
func _spawn_loves_and_starts() -> void:
	# 这里越远纹理越小 但是变化幅度不大
	for i in range(20):
		var t: Sprite2D = Sprite2D.new()
		if randi_range(0, 5) <= 1: # 最后部分爱心稳定比普通纹理要多
			t.texture = START
			t.modulate = Color(0.71, 0.361, 0.388, 1.0)
			t.scale = Vector2.ONE * randf_range(0.8, 2)
		else:
			t.texture = LOVE
			t.modulate = Color(0.863, 0.078, 0.298, 1.0)
			t.scale = Vector2.ONE * randf_range(0.8, 4) * 0.245 # 这里后面乘的是因为换了更大一点的贴图
		add_child(t)
		
		t.modulate.a = 0.0 # 开始隐藏 - 由设置a值而不是hide
		
		var t_tween: Tween = create_tween() # 同样是独立的补间
		
		# 这里同上
		var angle: float = randf_range(0, TAU)
		var radius: float = randf_range(160, 350)
		var direction: Vector2 = Vector2(cos(angle), sin(angle)) # 移动方向
		# 启动时间也是对轴的一部分
		
		# 第一段突然出现的移动
		t.position = direction * radius * 0.95 # 直接设置
		if i == 0:
			LevelBus.true_stage_change.emit(1)
			t_tween.tween_interval(0.7) # 添加一个前置延迟 保证动画手部落下的时候能和后续绽放对上轴
		
		
		t_tween.tween_property(t, 'modulate:a', randf_range(0.6, 0.8), 0.1) # 给与一个时间显示 -> 这里会直接过滤掉一部分移动 直接从外圆环出现
		# 第二段特别慢的缓动
		t_tween.tween_property(t, "position", direction * radius, 1.5).set_ease(Tween.EASE_OUT) # 向外扩散
		t_tween.parallel().tween_property(t, 'modulate:a', 0.0, 0.1).set_delay(1.60)
		
		if i == 0:
			t_tween.parallel().tween_callback(func(): LevelBus.true_stage_change.emit(2)).set_delay(0.4) # 延迟插手
		
		t_tween.tween_callback(func(): t.queue_free()) # 回调中释放
		await get_tree().create_timer(0.005, false).timeout # 添加一个极短的时间差营造出星星远远不断而不是同时向中心移动
	
	# 最后保持大笑
	await get_tree().create_timer(1.4, false).timeout
	LevelBus.true_stage_change.emit(3)
	await get_tree().create_timer(0.6, false).timeout
	SceneHelper._reto_level(LevelManager.level_index + 1)
