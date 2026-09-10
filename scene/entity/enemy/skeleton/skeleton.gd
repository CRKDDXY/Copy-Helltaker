class_name Sk extends TextureRect

# 骷髅怪

@onready var anima: AnimatedSprite2D = $AnimatedSprite2D

# 残骸
const WRECKAGE: PackedScene = preload("res://scene/entity/enemy/skeleton/wreckage/wreckage.tscn")

func _ready() -> void:
	anima.animation_finished.connect(_anima_finished)

# 收击
func _get_hurt(dir: Vector2i) -> void:
	if dir.x == -1:
		anima.flip_h = false
	elif dir.x == 1:
		anima.flip_h = true
	anima.stop()
	anima.play("hurt")
	LevelHelper._vfx_add(position, LevelHelper.SK_HURT) # 受击效果
	LevelHelper._vfx_add(position, LevelHelper.MOVE_BUBBLE) # 地面气泡

# 死亡
func _get_die() -> void:
	anima.hide()
	LevelHelper._vfx_add(position, LevelHelper.SK_HURT) # 受击效果
	for i in range(randi_range(10, 14)):
		var wr: Wreckage = WRECKAGE.instantiate()
		get_parent().add_child(wr)
		wr.global_position = anima.global_position - wr.size / 2 - Vector2(0, 10) # 神秘的硬编码
		wr._start() # 启动

func _anima_finished() -> void:
	if ["hurt"].find(anima.animation) != -1:
		anima.play("idle")

# 判定本次移动过后是否还存活 也就是是否被踢到墙上了
func _is_live(pos: Vector2, dir: Vector2i) -> bool:
	return LevelHelper._try_move(pos, dir).size() == 0
