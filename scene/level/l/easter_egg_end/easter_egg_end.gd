extends Control

@export var end_ccs: Array[CcData]

@onready var para1: Sprite2D = $Background/Para1
@onready var para2: Sprite2D = $Background/Para1/Para2

var _is_start: bool = false
var _para_speed: float = 55
var _tween: Tween

func _ready() -> void:
	# 复用之前的一些信号
	LevelBus.zdrada_fire.connect(func(): $Help/RubbHands.show())
	LevelBus.chain_anima.connect(func(): $Help/RubbHands.hide())
	LevelBus.lh_appear.connect(func(): para1.hide())
	LevelManager.level_index = 102
	para2.material = para1.material # 共同开屏shaderg
	_start()

func _start() -> void:
	await get_tree().create_timer(2.5).timeout
	_is_start = true
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_method(_set_reveal, 0.0, 1.0, 0.3).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_callback(func(): CcBus.help_bus.emit(end_ccs))

func _set_reveal(value: float) -> void:
	para1.material.set_shader_parameter("reveal", value)

func _process(delta: float) -> void:
	if _is_start:
		para1.position.x += _para_speed * delta
		if para1.position.x >= 648.0:
			para1.position.x = -709.0
