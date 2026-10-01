extends Control

# 玩家死亡画面的演绎界面 一次性的

@onready var blackground: ColorRect = $Blackground
@onready var anima_point: Control = $Point # 找动画定位的
@onready var anima: AnimatedSprite2D = $Point/AnimatedSprite2D

var _tween: Tween

func _ready() -> void:
	LevelBus.hero_died.connect(_hero_died)
	LevelBus.hero_died_no_pos.connect(_hero_died_no_pos)

func _hero_died_no_pos() -> void:
	_hero_died(LevelManager.hero.global_position + LevelManager.hero.size / 2 - Vector2(0, 10))

func _hero_died(hero_pos: Vector2) -> void:
	LevelManager._set_game_state(LevelManager.GAME_STATE.DIE) # 立马切换到死亡状态
	anima_point.global_position = hero_pos + Vector2(0, -20) # 这里得用全局
	anima.show()
	anima.stop() # 重置
	anima.play("die")
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(anima, "modulate:a", 1.0, 0.01)
	_tween.parallel().tween_property(blackground, "color:a", 1.0, 0.01) # 很快 但并不是直接出现
	_tween.parallel().tween_callback(
		func():
			SceneHelper._reto_level(LevelManager.level_index) # 死亡过后向当前关卡跳跃重置
	).set_delay(0.7)
