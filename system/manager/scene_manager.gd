extends Node

# 场景管理器
# 主要是异步加载跳转

signal thread_load_finished() # 加载完成信号

var scene_path: String # 加载路径
var status: int # 加载对象(ThreadLoadStatus此处获取的是枚举类型)
var is_scene_changing: bool = false # 是否正在切换场景中

func _ready() -> void:
	pass
	thread_load_finished.connect(
		func(scene: PackedScene): 
			get_tree().change_scene_to_packed(scene) # 切换
			# await Loading._out_dark() # 拉下黑幕过后再释放标志位
			is_scene_changing = false
	)

# 切换场景
func change_scene_async(goal_scene_path: String):
	# 标志位设置
	scene_path = goal_scene_path
	is_scene_changing = true
	# 通知加载界面挂起
	# await Loading._into_dark() # 等拉起黑幕后开始加载
	# 开始异步加载
	var error = ResourceLoader.load_threaded_request(scene_path, "PackedScene", true) # 加载对象类型为PackedScene场景
	if error != OK:
		push_error("无法加载该场景:", scene_path)

# 每游戏帧查询加载进度
func _process(_delta: float) -> void:
	if is_scene_changing:
		status = ResourceLoader.load_threaded_get_status(scene_path)
		match status:
			ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				pass
			ResourceLoader.THREAD_LOAD_LOADED:
				thread_load_finished.emit(ResourceLoader.load_threaded_get(scene_path)) # 加载完成 场景切换
			ResourceLoader.THREAD_LOAD_FAILED:
				push_error("加载失败")
