extends Control

# 血条控制 单脚本

@onready var _hp_bar: ColorRect = $ColorRect # 血条白条

@export var help: HelpOrEnd # 对话界面
@export var _total_hp: int = 6 # 单个锁链血量为6
@export var judge: Judgement # 审判动画
@export var end_ccs: Array[CcData] # 结束部分

var _hp: int = 0

const BASE_LENGTH: float = 352.0 # 基础长度

func _ready() -> void:
	LevelBus.chain_angle_injured.connect(_get_hurt) # 确认受伤
	_hp_set.call_deferred() # 等导出数据就绪再赋值

#func _input(event: InputEvent) -> void:
	#if event is InputEventKey:
		#if event.keycode == KEY_P:
			#help._normal(end_ccs)

func _hp_set() -> void:
	_hp = _total_hp

# 受伤
func _get_hurt() -> void:
	_hp -= 1
	_hp_bar.size.x = BASE_LENGTH * (float(_hp) / float(_total_hp))
	if _hp == 0:
		LevelBus.chain_all_died.emit()
		hide()
		await get_tree().create_timer(0.5, false).timeout
		judge._start()
		LevelBus.true_end_shake.emit() # 震动
		await get_tree().create_timer(0.7, false).timeout
		help._normal(end_ccs)
