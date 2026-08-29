extends Label

func _ready() -> void:
	CcBus.talker_name_change.connect(_talker_name_change)

# 修改名称
func _talker_name_change(talker_name: String) -> void:
	text = talker_name
