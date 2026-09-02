class_name TextContent extends Control

# 对话组件 -> 这里的代码是从menu脚本里面提炼的 但是前者并没有调此处的接口

@onready var _name: Label = $VBoxContainer/Name # 说话者名称
@onready var _content: Label = $VBoxContainer/TalkContent # 说话内容
@onready var selete_buttons: SeleteButtons = $VBoxContainer/SeleteButtons # 选项
@onready var level_selete: LevelSelete = $VBoxContainer/LevelSelete # 关卡选项
@onready var anima_tip: Control = $VBoxContainer/AnimaTip # 对话提示标

@onready var cg: CG = $Cg # cg

# 刷新对话内容
func _update_size_and_sentence(cc: CcData) -> void:
	CcBus.talker_name_change.emit(cc.talker_name)
	CcBus.next_sentence.emit(cc.content)
	#if cc.hide_back:
		#background.hide()
	if cc.is_appear:
		SideImageBus.side_image_appear.emit(cc.side_image)
	else:
		SideImageBus.side_image_change.emit(cc.side_image)
	if cc.side_image == null:
		SideImageBus.side_image_hide.emit()
	if cc.cg_image != null:
		cg.show()
		cg._appear(cc.cg_image, cc.cg_back) # 显示
	else:
		cg.hide()
