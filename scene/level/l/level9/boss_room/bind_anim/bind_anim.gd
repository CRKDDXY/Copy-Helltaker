extends Node2D

# 第九关场景3开头部分的锁链动画

@onready var bind_chain: Sprite2D = $BindChain
@onready var bind_chain2: Sprite2D = $BindChain2
@onready var anima: AnimatedSprite2D = $AnimatedSprite2D


var once: bool = true
var to_end: bool = false
var _tween: Tween

func _ready() -> void:
	LevelBus.chain_anima.connect(
		func():
			show()
			_start()
	)
	
	anima.frame_changed.connect(_anima_frame_changed)
	_init_material(bind_chain)
	_init_material(bind_chain2)
	_init_material($BindChain/JBindChainB)
	_init_material($BindChain2/JBindChainB)

# 深拷贝单独赋予shader
func _init_material(goal: Sprite2D) -> void:
	var shader: ShaderMaterial = goal.material.duplicate(true)
	goal.material = shader

# 纹理设置
func _set_white_value(value: float, goal: Sprite2D) -> void:
	var shader: ShaderMaterial = goal.material
	shader.set_shader_parameter("white_blend", value)

# 锁链显示部分
func _start() -> void:
	var base_scale1: Vector2 = bind_chain.scale
	var base_scale2: Vector2 = bind_chain2.scale
	bind_chain.scale = bind_chain.scale - Vector2.ONE * 0.05
	bind_chain2.scale = bind_chain2.scale - Vector2.ONE * 0.05
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(bind_chain, "modulate:a", 1.0, 0.4)
	_tween.parallel().tween_property(bind_chain2, "modulate:a", 1.0, 0.4)
	_tween.parallel().tween_property(bind_chain, "scale", base_scale1, 0.4)
	_tween.parallel().tween_property(bind_chain2, "scale", base_scale2, 0.4)
	# 去除白色部分
	_tween.tween_method(_set_white_value.bind(bind_chain), 1.0, 0.0, 0.5)
	_tween.parallel().tween_method(_set_white_value.bind(bind_chain2), 1.0, 0.0, 0.5)
	_tween.parallel().tween_method(_set_white_value.bind($BindChain/JBindChainB), 1.0, 0.0, 0.5)
	_tween.parallel().tween_method(_set_white_value.bind($BindChain2/JBindChainB), 1.0, 0.0, 0.5)
	# 常态循环
	await _tween.finished
	var _hx_tween: Tween = TweenHelper.reset(self, _tween).set_loops()
	_hx_tween.tween_property(bind_chain, "modulate:a", 95.0 / 255.0, 1.0)
	_hx_tween.parallel().tween_property(bind_chain2, "modulate:a", 95.0 / 255.0, 1.0)
	_hx_tween.tween_property(bind_chain, "modulate:a", 194.0 / 255.0, 1.0)
	_hx_tween.parallel().tween_property(bind_chain2, "modulate:a", 194.0 / 255.0, 1.0)

# 锁链收束
func _gather_up() -> void:
	var base_scale1: Vector2 = bind_chain.scale
	var base_scale2: Vector2 = bind_chain2.scale
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(bind_chain, "scale", base_scale1 + Vector2.ONE * 0.05, 0.1)
	_tween.parallel().tween_property(bind_chain2, "scale", base_scale2 + Vector2.ONE * 0.05, 0.1)
	_tween.parallel().tween_property(bind_chain, "position", bind_chain.position + Vector2(0, 15), 0.1)
	_tween.parallel().tween_property(bind_chain2, "position", bind_chain2.position + Vector2(0, 15), 0.1)
	
	_tween.tween_property(bind_chain, "scale", base_scale1, 0.1)
	_tween.parallel().tween_property(bind_chain2, "scale", base_scale2, 0.1)
	_tween.parallel().tween_property(bind_chain, "position", bind_chain.position + Vector2(0, 15), 0.1)
	_tween.parallel().tween_property(bind_chain2, "position", bind_chain2.position + Vector2(0, 15), 0.1)
	await _tween.finished
	bind_chain.hide()
	bind_chain2.hide()
	$JBindAnim.hide()
	$"JBindAnim(1b)".hide()
	$Handle.show()
	await get_tree().create_timer(0.07, false).timeout
	$Handle.texture = preload("res://asset/helltaker/texture/entity/demon/judgement/j_bindAnim (4).png")
	await get_tree().create_timer(0.07, false).timeout
	$Handle.texture = preload("res://asset/helltaker/texture/entity/demon/judgement/j_bindAnim (5).png")
	await get_tree().create_timer(0.07, false).timeout
	$Handle.hide()
	anima.show()
	anima.stop()
	anima.play("default")
	to_end = true

# 这里设置动画倍速
func _anima_frame_changed() -> void:
	if [0, 3, 11].find(anima.frame) != -1: # 以上帧数会明显停顿
		anima.speed_scale = 0.2
	else:
		anima.speed_scale = 1.0

func _input(event: InputEvent) -> void:
	if visible == false:
		return
	if event is InputEventKey:
		if event.is_action_pressed("ui_accept") and once:
			once = false
			_gather_up()
		if event.is_action_pressed("ui_accept") and to_end:
			queue_free()
