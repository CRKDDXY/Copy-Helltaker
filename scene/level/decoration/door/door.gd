class_name Door extends Box

# 带锁的门禁止被踢动
func _can_move(_pos: Vector2, _dir: Vector2i) -> bool: 
	return false
