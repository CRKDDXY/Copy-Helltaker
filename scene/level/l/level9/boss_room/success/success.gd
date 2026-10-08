extends Control

@onready var success_anima: AnimatedSprite2D = $Fonts/SuccessAnima
@onready var xdl: AnimatedSprite2D = $XDL
@onready var xdr: AnimatedSprite2D = $XDR

var _tween: Tween

func _ready() -> void:
	hide()
	_dip_copy_shader(xdl)
	_dip_copy_shader(xdr)
	LevelBus.end_success.connect(_start)

# 深拷贝shader
func _dip_copy_shader(goal: AnimatedSprite2D) -> void:
	var shader: ShaderMaterial = goal.material.duplicate(true)
	goal.material = shader

func _start() -> void:
	if LevelManager.level_index != 102:
		LevelManager.help._set_state(true) # 直接设置为正确 方便最后触发胜利信号
	show()
	success_anima.play("default")
	xdl.play("Appear")
	xdr.play("Appear")
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_method(_set_white_value.bind(xdl), 1.0, 0.0, 0.2)
	_tween.parallel().tween_method(_set_white_value.bind(xdr), 1.0, 0.0, 0.2)
	await xdl.animation_finished
	xdl.play("Idle")
	xdr.play("Idle")

func _set_white_value(value: float, goal: AnimatedSprite2D) -> void:
	var shader: ShaderMaterial = goal.material
	shader.set_shader_parameter("white_blend", value)

func _input(event: InputEvent) -> void:
	if visible == false:
		return
	if event is InputEventKey:
		if event.is_action_pressed("ui_accept"):
			hide()
			queue_free()
