class_name ChainAngle extends Sprite2D

@export var _slef_tile_local_pos: Vector2i = Vector2i.ZERO # 本体位置

@onready var broken: Sprite2D = $Broken # 被破坏后的纹理

var _hp: int = 6 # 默认血量
var _is_live: bool = false # 是否存活 或者说显示 -> 是否出伤
var shader: ShaderMaterial
var _tween: Tween

var base_pos: Vector2 = Vector2.INF # 最初位置
var _is_shaking: bool = false # 是否震动
var shake_intensity: Vector2 = Vector2(7,7)  # 震动强度（像素）
var _frame_count: int = 0: # 频率控制
	set(value):
		_frame_count = value
		if _frame_count == 0:
			position = base_pos # 归位
var update_interval: int = 3 # 震动帧率控制

func _ready() -> void:
	LevelBus.hit_chain_angle.connect(_get_hurt)
	shader = material.duplicate(true) # 深拷贝一个来用
	material = shader

func _start() -> void:
	_is_live = true
	show()
	_be_hurting() # 调用一次受伤演绎进入常态循环

# 受伤
func _get_hurt(hero_pos: Vector2i, dir: Vector2i) -> void:
	if _is_live == false:
		return
	# print(hero_pos + dir)
	if hero_pos + dir != _slef_tile_local_pos:
		return
	_hp -= 1
	LevelManager.hero._anima_change("kick") # 调用hero踢动画
	_be_hurting(true, dir) # 受伤演绎
	LevelBus.chain_angle_injured.emit() # 确认受伤
	if _hp == 0:
		_is_live = false
		_died()

# 受伤演绎 - 与出现同理
func _be_hurting(is_hurt: bool = false, dir: Vector2 = Vector2.ZERO) -> void:
	TweenHelper.kill(_tween) # 停止该补间
	modulate.a = 1.0
	shader.set_shader_parameter("white_blend", 1.0)
	await get_tree().create_timer(0.15, false).timeout
	shader.set_shader_parameter("white_blend", 0.0)
	modulate.a = 194.0 / 255.0
	_tween = TweenHelper.reset(self, _tween).set_loops()
	_tween.tween_property(self, "modulate:a", 95.0 / 255.0, 1.0)
	_tween.tween_property(self, "modulate:a", 194.0 / 255.0, 1.0)
	if is_hurt: # 是否震动
		if _hp != 0:
			LevelHelper._vfx_add(LevelManager.hero.position + dir * 67, LevelHelper.SK_HURT)
		if base_pos == Vector2.INF:
			base_pos = position # 震动开始前设置最初位置
		_frame_count = 0
		_is_shaking = true

# 破坏演绎
func _died() -> void:
	LevelBus.true_end_shake.emit() # 震动
	self_modulate.a = 0.0
	broken.show()
	# 深拷贝shader进行设置
	var b_shader: ShaderMaterial = broken.material.duplicate(true)
	broken.material = b_shader
	b_shader.set_shader_parameter("white_blend", 1.0)
	await get_tree().create_timer(0.15, false).timeout
	b_shader.set_shader_parameter("white_blend", 0.0)
	broken.modulate.a = 194.0 / 255.0
	_tween = TweenHelper.reset(self, _tween).set_loops()
	_tween.tween_property(broken, "modulate:a", 95.0 / 255.0, 0.5)
	_tween.tween_property(broken, "modulate:a", 194.0 / 255.0, 0.5)
	await get_tree().create_timer(0.3, false).timeout
	queue_free() # 默认演绎后清除

# 震动
func _process(_delta: float) -> void:
	if _is_shaking == false:
		return
	# 频率控制
	_frame_count += 1
	if _frame_count % update_interval != 0:
		return
	if _frame_count == 18: # 设定振动x次 y帧内完成
		_frame_count = 0
		_is_shaking = false
		return
	# 生成随机偏移
	var shake_offset = Vector2(
		round(randf_range(-1.0, 1.0) * shake_intensity.x),
		round(randf_range(-1.0, 1.0) * shake_intensity.y)
	)
	position = base_pos + shake_offset
