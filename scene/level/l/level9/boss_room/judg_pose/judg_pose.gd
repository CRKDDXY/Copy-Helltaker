extends Node2D

@onready var true_back: TextureRect = $TrueBack
@onready var light_back: TextureRect = $TrueBack/LightBack
@onready var bg_m2: TextureRect = $BGM2
@onready var anima1: AnimatedSprite2D = $AnimatedSprite2D
@onready var anima2: AnimatedSprite2D = $AnimatedSprite2D2

@onready var penta1: Sprite2D = $PentaGraphic1
@onready var penta2: Sprite2D = $PentaGraphic2

var _tween: Tween

func _ready() -> void:
	LevelBus.judg_pose.connect(_start)

func _start() -> void:
	show()
	
	anima1.stop()
	anima1.play("default")
	_tween = TweenHelper.reset(self, _tween)
	
	_tween.tween_property(anima1, "scale", Vector2.ONE * 0.95, 0.1)
	_tween.parallel().tween_property(anima1, "position", anima1.position + Vector2(0, 25), 0.1)
	
	await anima1.animation_finished

	anima1.hide()
	
	anima2.show()
	anima2.stop()
	anima2.play("default")
	
	_tween = TweenHelper.reset(self, _tween)
	
	var bg_m2_base_pos: Vector2 = bg_m2.position
	
	# 最初快速的背景板移动
	_tween.tween_property(bg_m2, "position", bg_m2_base_pos + Vector2(0, 495), 0.1)
	_tween.parallel().tween_property($ColorRect, "position:y", -1098.0, 0.1)
	_tween.parallel().tween_property(true_back, "position:y", -420.0, 0.1)
	
	# 光圈
	_tween.parallel().tween_property(penta1, "modulate:a", 0.5, 0.1)
	_tween.parallel().tween_property(penta2, "modulate:a", 0.5, 0.1)
	
	_tween.parallel().tween_property(penta1, "scale", Vector2.ONE * 0.9, 0.1)
	_tween.parallel().tween_property(penta2, "scale", Vector2.ONE * 0.8, 0.1)
	
	_tween.parallel().tween_property(penta1, "rotation_degrees", -100.75, 0.1)
	_tween.parallel().tween_property(penta2, "rotation_degrees", -87.5, 0.1)
	
	_tween.tween_property(bg_m2, "position", bg_m2_base_pos + Vector2(0, 595), 0.3)
	_tween.parallel().tween_property(true_back, "position:y", -240.0, 0.3)
	_tween.parallel().tween_property(light_back, "modulate:a", 1.0, 0.3)
	
	# 光圈
	_tween.parallel().tween_property(penta1, "modulate:a", 1.0, 0.1)
	_tween.parallel().tween_property(penta2, "modulate:a", 1.0, 0.1)
	
	_tween.parallel().tween_property(penta1, "scale", Vector2.ONE * 1.05, 0.2)
	_tween.parallel().tween_property(penta2, "scale", Vector2.ONE * 0.65, 0.2)
	
	_tween.parallel().tween_property(penta1, "rotation_degrees", -180, 0.2)
	_tween.parallel().tween_property(penta2, "rotation_degrees", -120, 0.2)
	
	# 审判立绘的变化
	_tween.parallel().tween_property(anima2, "position:y", 8.0, 0.1)
	_tween.parallel().tween_property(anima2, "scale", Vector2.ONE * 0.807, 0.1)
	
	_tween.tween_property(light_back, "modulate:a", 0.0, 0.3)
	
	await _tween.finished
	
	_tween = TweenHelper.reset(self, _tween).set_loops()
	_tween.tween_property(penta1, "modulate:a", 0.6, 1)
	_tween.parallel().tween_property(penta2, "modulate:a", 0.6, 1)
	
	_tween.tween_property(penta1, "modulate:a", 1.0, 1)
	_tween.parallel().tween_property(penta2, "modulate:a", 1.0, 1)

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_action_pressed("ui_accept") and visible == true:
			SceneManager.change_scene_async("res://scene/level/l/level9/boss_room/boss_room_4.tscn", true)
