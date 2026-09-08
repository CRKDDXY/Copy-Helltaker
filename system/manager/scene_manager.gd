extends Node

# 场景管理器
# 主要是异步加载跳转

signal thread_load_finished(scene: PackedScene) # 加载完成信号

var scene_path: String # 加载路径
var status: int # 加载状态(ThreadLoadStatus此处获取的是枚举类型)
var is_scene_changing: bool = false # 是否正在切换场景中
var is_need_loading: bool = false

func _ready() -> void:
	thread_load_finished.connect(_load_finish) # 加载完毕跳转信号

# 加载结束 进行跳转
func _load_finish(scene: PackedScene) -> void:
	get_tree().change_scene_to_packed(scene) # 切换
	if is_need_loading:
		await Loading._out_loading() # 拉下黑幕过后再释放标志位
	is_scene_changing = false

# 切换场景
func change_scene_async(goal_scene_path: String, need_loading: bool = false):
	LevelManager.game_state = LevelManager.GAME_STATE.NORMAL # 重置状态 主要是解除暂停
	# 控制场景切换的频率
	if is_scene_changing:
		return
	# 标志位设置
	scene_path = goal_scene_path
	is_scene_changing = true
	# 通知加载界面挂起
	is_need_loading = need_loading # 记录标志位 结束的是否判定是否需要调用
	if need_loading:
		await Loading._in_loading() # 等拉起黑幕后开始加载
	# 开始异步加载
	var error = ResourceLoader.load_threaded_request(scene_path, "PackedScene", false) # 加载对象类型为PackedScene场景
	if error != OK:
		push_error("无法加载该场景:", scene_path)

# 每游戏帧查询加载进度
func _process(_delta: float) -> void:
	if is_scene_changing:
		status = ResourceLoader.load_threaded_get_status(scene_path)
		match status:
			ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				pass # 加载中
			ResourceLoader.THREAD_LOAD_LOADED:
				thread_load_finished.emit(ResourceLoader.load_threaded_get(scene_path)) # 加载完成 场景切换
			ResourceLoader.THREAD_LOAD_FAILED:
				push_error("加载失败")
			ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				pass
