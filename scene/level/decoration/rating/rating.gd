extends Control

# 评分ui

@onready var hbox: HBoxContainer = $HBoxContainer
@onready var score: Label = $HBoxContainer/Label/Label # hbox自动扩张的问题 叠了一个label

var score_number: int = 1
var _tween: Tween
var _active: bool = false

const GOAL_POS: Vector2 = Vector2(499.5, 552.0)

const TEN: CcData = preload("res://resource/cc_data/level/2/help/7.tres")
const OTHER: CcData = preload("res://resource/cc_data/level/2/help/6.tres")

func _ready() -> void:
	hbox.hide()
	LevelBus.server_rating.connect(_start)

# 出现
func _start() -> void:
	CcBus.anima_tip_hide.emit()
	_active = true
	hbox.position = GOAL_POS + Vector2(0, 200)
	hbox.show()
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(hbox, "position", GOAL_POS, 0.15)

func _input(event: InputEvent) -> void:
	if _active == false:
		return
	if event is InputEventKey:
		if event.is_action_pressed("ui_accept"):
			_active = false
			_to_add_help() # 根据分数进行内容附加
			hbox.hide()
		elif event.is_action_pressed("ui_left"):
			_score_change(-1)
		elif event.is_action_pressed("ui_right"):
			_score_change(1)

# 分数修改
func _score_change(dir: int) -> void:
	score_number += dir
	if score_number > 10:
		score_number = 1
	elif score_number < 1:
		score_number = 10
	score.text = str(score_number)

# 确认过后向help部分附加ccdata
func _to_add_help() -> void:
	if score_number == 10:
		CcBus.help_content_additional.emit(TEN)
	else:
		CcBus.help_content_additional.emit(OTHER)
