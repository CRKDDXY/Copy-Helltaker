extends Node

# 别西卜结局/彩蛋结局

@export var at_door: Array[CcData]

@onready var background: Control = $BPX/BackGround
@onready var door: AnimatedSprite2D = $BPX/Door
@onready var light: AnimatedSprite2D = $BPX/Light

var once: bool = true
var _is_decrypting: bool = false

var now_index: int = 0
var answer: Array[Vector2i] = [
	Vector2i(0, 1),
	Vector2i(0, -1),
	Vector2i(1, 0),
	Vector2i(0, -1),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, 1),
	Vector2i(-1, 0),
	Vector2i(0, -1),
	Vector2i(0, 1),
	Vector2i(1, 0),
	Vector2i(0, -1)
]

var _tween: Tween
var before_door: bool = true

func _ready() -> void:
	LevelBus.moved_pos.connect(_hero_moved_at) # 启动
	LevelBus.hero_moving.connect(_hero_moved_dir)
	light.animation_finished.connect(func(): light.hide())
	# 重置为独一shader
	var shader: ShaderMaterial = door.material.duplicate(true)
	door.material = shader

# 启动
func _hero_moved_at(hero_pos: Vector2i) -> void:
	if hero_pos == Vector2i(8, 2) and _is_decrypting == false and once:
		now_index = 0
		_is_decrypting = true
	elif hero_pos == Vector2i(8, 1) and once == false and before_door: # 对话
		before_door = false
		CcBus.help_bus.emit(at_door)
	elif hero_pos == Vector2i(8, 0) and once == false: # 进门
		SceneHelper._easter_egg()

# 方向
func _hero_moved_dir(dir: Vector2i) -> void:
	if _is_decrypting:
		if dir == answer[now_index]:
			now_index += 1
		else: # 走错一步就重置
			_is_decrypting = false
			now_index = 0
		if now_index == 12:
			once = false
			_is_decrypting = false
			
			background.show()
			await get_tree().create_timer(0.1, false).timeout
			background.hide()
			LevelBus.true_end_shake.emit()
			_door_appear()

# 门出现
func _door_appear() -> void:
	door.show()
	door.play("default")
	light.show()
	light.play("default")
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(door, "scale", Vector2.ONE * 0.8, 0.15)
	_tween.tween_property(door, "scale", Vector2.ONE * 0.65, 0.15)
	_tween.parallel().tween_method(_set_white, 1.0, 0.0, 0.1)

func _set_white(value: float) -> void:
	var shader: ShaderMaterial = door.material
	shader.set_shader_parameter("white_blend", value)
