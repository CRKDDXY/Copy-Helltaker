extends Control

# 菜单页面

@onready var _up: ColorRect = $Background/Up
@onready var _dwon: ColorRect = $Background/Down

var _tween: Tween

func _ready() -> void:
	_in_game()

# 进入游戏的时候 -> 拉开帷幕
func _in_game() -> void:
	_tween = TweenHelper.reset(self, _tween)
	_tween.tween_property(_up, "position", Vector2(0, -609.0), 0.3)
	_tween.parallel().tween_property(_dwon, "position", Vector2(0, 116.0), 0.3)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed == false and event.keycode == KEY_SPACE:
			CcBus.talker_name_change.emit("•  别西卜, 苍蝇女王  •")
			CcBus.next_sentence.emit("欢迎,小家伙,不用管我.\n我...只是个老苍蝇而已.")
			SideImageBus.side_image_appear.emit("res://asset/helltaker/texture/entity/demon/beelzebub/beel_fly.png")
