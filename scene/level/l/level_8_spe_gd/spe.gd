extends Control

# 第八关对话部分的特殊演绎

@onready var anima_main: AnimatedSprite2D = $AnimatedSprite2D
@onready var anima_face: AnimatedSprite2D = $AnimatedSprite2D/Face

@onready var _le: TextureRect = $TextureRectLE
@onready var _ri: TextureRect = $TextureRectRI

var _tween: Tween

const FIRST_TALK: CcData = preload("res://resource/cc_data/level/8/end/2.tres")

func _ready() -> void:
	LevelBus.lh_appear.connect(_lh_appear) # 路西法出现

func _lh_appear() -> void:
	LevelManager.spe_playing = true
	await get_tree().create_timer(0.45, false).timeout
	SideImageBus.side_image_hide.emit()
	show()
	anima_main.play("default")
	await anima_main.animation_finished
	await get_tree().create_timer(0.3, false).timeout
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_method(_xiaodi_appear.bind(_le), _le.position + Vector2(100, 0), _le.position, 0.2).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_le, "modulate:a", 1.0, 0.2).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_method(_xiaodi_appear.bind(_ri), _ri.position + Vector2(100, 0), _ri.position, 0.2).set_delay(0.15).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_ri, "modulate:a", 1.0, 0.2).set_delay(0.15).set_ease(Tween.EASE_OUT)
	await _tween.finished
	await get_tree().create_timer(0.3, false).timeout
	anima_face.play("default")
	await anima_face.animation_finished
	await get_tree().create_timer(1.0, false).timeout
	anima_main.hide() # 动画这边隐藏 让立绘回归side节点控制
	CcBus.help_next_c.emit(FIRST_TALK)
	# 附加后续的第一个选项
	CcBus.help_content_additional.emit(preload("res://resource/cc_data/level/8/end/3.tres"))
	CcBus.help_content_additional.emit(preload("res://resource/cc_data/level/8/end/4.tres"))
	CcBus.help_content_additional.emit(preload("res://resource/cc_data/level/8/end/5.tres"))
	CcBus.help_content_additional.emit(preload("res://resource/cc_data/level/8/end/6.tres"))
	CcBus.help_content_additional.emit(preload("res://resource/cc_data/level/8/end/7.tres"))
	LevelManager.spe_playing = false # 释放控制权

func _xiaodi_appear(value: Vector2, goal: TextureRect) -> void:
	goal.position = value
