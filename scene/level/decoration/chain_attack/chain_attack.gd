class_name ChainAttack extends TextureRect

@onready var chains: Node2D = $ChainLinks

var _anyway: bool = true: # 横竖
	set(value):
		_anyway = value
		if value == false:
			chains.rotation_degrees = 90
			z_index = 3
			position += Vector2(48.5, -12.5) # 硬编码位置矫正
var _is_working: bool = false
var _tween : Tween

func _ready() -> void:
	LevelBus.delta_judge.connect(_attack_judge)
	_start()

func _start() -> void:
	chains.modulate.a = 42.0 / 255.0 # 初始淡化提示
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(chains, "scale:x", 0.1, 0.3)
	_tween.tween_callback(
		func():
			_is_working = true
			chains.scale.x = 0.5
			chains.modulate.a = 1.0
	).set_delay(0.1) # 生效延迟
	_tween.tween_property(chains, "scale:x", 0.1, 0.2)
	await _tween.finished
	LevelHelper._delete_map(self)

# 攻击判定
func _attack_judge(hero_map_loacl: Vector2i) -> void:
	if LevelManager.hero.invincible: # 上帝模式不吃光链伤害
		return
	if _is_working:
		var self_map_loacl: Vector2i = LevelHelper._get_map_loacl(self)
		# print([hero_map_loacl.x, self_map_loacl.x],[hero_map_loacl.y, self_map_loacl.y])
		if _anyway:
			if self_map_loacl.x != hero_map_loacl.x:
				return
		else:
			if self_map_loacl.y != hero_map_loacl.y:
				return
		LevelManager.hero._get_hurt(self)
		LevelBus.true_end_shake.emit()
		_is_working = false # 单个链条只能触发一次攻击

# 获取攻击者名称
func get_global_name() -> String:
	return "ChainAttack"
