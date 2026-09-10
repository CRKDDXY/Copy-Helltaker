class_name Wreckage extends TextureRect

@export var wreckage: Array[Texture] # 残骸纹理

var _velocity: Vector2 = Vector2(0, -1400) # 速度
var _angular_speed: float = 10 # 旋转的角速度
var gravity: float = 2400.0 * 2.25 # 加速度

# 由生成方调用：给定爆点中心、初速度、角速度
func _start() -> void:
	texture = wreckage.pick_random() # 随机取一个残骸
	size = texture.get_size()
	pivot_offset = size * 0.5 # 取图片中心 设置偏移 后续为中心旋转
	rotation = randf_range(-PI, PI) # 随机一个初始角度
	_velocity.x = randf_range(-700, 700) # 随机x轴速度
	_velocity.y = randf_range(-300, -1300) * 1.5 # 随机y轴速度

func _process(delta: float) -> void:
	_velocity.y += gravity * delta
	position += _velocity * delta
	rotation += _angular_speed * delta
	if position.y > 720 + 100: # 落到屏幕下面 额外加一点纹理大小
		set_process(false)
		queue_free()
