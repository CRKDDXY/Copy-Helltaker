class_name TextContent extends Control

# 对话组件 -> 这里的代码是从menu脚本里面提炼的 但是前者并没有调此处的接口

@onready var _name: Label = $VBoxContainer/Name # 说话者名称
@onready var _content: Label = $VBoxContainer/TalkContent # 说话内容
@onready var selete_buttons: SeleteButtons = $VBoxContainer/SeleteButtons # 选项
@onready var level_selete: LevelSelete = $VBoxContainer/LevelSelete # 关卡选项
@onready var anima_tip: Control = $VBoxContainer/AnimaTip # 对话提示标
@onready var success: SuccessAnima = $VBoxContainer/Success # 成功

@onready var cg: CG = $Cg # cg

var _tween: Tween # 补间

# 刷新对话内容
func _update_size_and_sentence(cc: CcData, end: int = 1) -> void:
	
	# 特殊信号的释放为单独服务向
	if cc.spe_bus != LevelBus.SPEBUS.NONE:
		_sep_bus_handle(cc.spe_bus)
		if [
			LevelBus.SPEBUS.LH_APPEAR,
			LevelBus.SPEBUS.DIALOGUE_BACK_APPEAR_9,
			LevelBus.SPEBUS.JUD_PUT_HAND,
			LevelBus.SPEBUS.CHAIN_ANIMA,
			LevelBus.SPEBUS.JUDG_POSE,
			LevelBus.SPEBUS.END_SUCCESS,
			LevelBus.SPEBUS.ZDRADA_FIRE
		].find(cc.spe_bus) == -1: # 自动触发部分 不需要另起一个data
			return
	
	CcBus.hide_dialogueback.emit(!cc.hide_back) # 对话背景板的显隐
	
	# 名称部分
	CcBus.talker_name_change.emit(cc.talker_name)

	# 选项部分
	if cc.selete.size() == 0:
		selete_buttons.hide()
		CcBus.next_sentence.emit(cc.content) # 文本设置
	else:
		# 给与选项
		_into_selete(cc.selete)

	# 立绘部分
	if cc.is_appear:
		SideImageBus.side_image_appear.emit(cc.side_image)
	else:
		SideImageBus.side_image_change.emit(cc.side_image)
	if cc.side_image == null:
		SideImageBus.side_image_hide.emit()
	
	# cg部分
	cg._processor(cc.cg_image, cc.cg_back)
	if cc.side_image != null:
		cg.hide()

	# 成功的小动画
	success._processor(end)
	if cc.success_anima: # 补丁
		success.visible = false
		anima_tip.show()
	else:
		anima_tip.visible = (end != 1) # Answer.SUCCESS 枚举传过来是1
		if cc.hide_anima_tip:
			CcBus.anima_tip_hide.emit()

# 展示功能选项按钮
func _into_selete(selete: Array[String]) -> void:
	_name.show()
	_content.show()
	selete_buttons.show()
	anima_tip.show()
	# 要对选项进行初始化
	selete_buttons._init_config(selete.size(), selete)
	_content.text += "\n\n\n\n\n\n\n\n\n\n\n"
	selete_buttons.offset_transform_position = Vector2.ZERO
	selete_buttons.show()
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(selete_buttons, "offset_transform_position", Vector2(0, -280), 0.2)
	_tween.tween_callback(func(): selete_buttons._button_update(0)).set_delay(0.05)

# 判定是否在选项状态中 这里会让出一次来自空格的确认
func _in_selete() -> bool:
	return selete_buttons.visible

# 获取选中的选项下标
func _get_selete_index() -> int:
	return selete_buttons.index

# 特殊演绎信号
func _sep_bus_handle(type: LevelBus.SPEBUS) -> void:
	match type:
		LevelBus.SPEBUS.RELEVEL: SceneHelper._reto_level(LevelManager.level_index) # 重置本关
		LevelBus.SPEBUS.RATING: LevelBus.server_rating.emit()
		LevelBus.SPEBUS.LH_APPEAR: LevelBus.lh_appear.emit()
		LevelBus.SPEBUS.JUMP_NEXT_Stage_9_1: LevelBus.bad_end.emit(LevelManager._get_bad_end_tip())
		# 第九关小关卡演绎部分
		LevelBus.SPEBUS.DIALOGUE_BACK_APPEAR_9: LevelBus.dialogue_back_appear.emit()
		LevelBus.SPEBUS.JUD_PUT_HAND: LevelBus.jud_put_hand.emit()
		LevelBus.SPEBUS.CHAIN_ANIMA: LevelBus.chain_anima.emit()
		LevelBus.SPEBUS.JUDG_POSE: LevelBus.judg_pose.emit()
		LevelBus.SPEBUS.END_SUCCESS: LevelBus.end_success.emit()
		LevelBus.SPEBUS.ZDRADA_FIRE: LevelBus.zdrada_fire.emit()
