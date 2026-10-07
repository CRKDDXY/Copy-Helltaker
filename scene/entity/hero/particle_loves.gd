extends Node2D

# 上帝模式的粒子发射器

var fps_count: int = 0 # 帧数计数器
var fps: int = 50 # 多少帧发射一个爱心粒子

const LOVE: PackedScene = preload("res://scene/entity/hero/particle_love.tscn")

func _process(_delta: float) -> void:
	if LevelManager.hero and LevelManager.hero.invincible:
		fps_count += 1
		if fps_count % fps == 0:
			var love: ParticleLove = LOVE.instantiate()
			add_child(love)
			love._start()
