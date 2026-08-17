class_name Main
extends Control
## 游戏根场景。
## 职责：承载各功能模块（当前挂载自动挂机战斗模块），并提供全局「退出」按钮。
##
## 后续阶段（重要）：
##   在此处加入「底部条窗口」初始化逻辑（DisplayServer 无边框/置顶/贴底/不抢焦点），
##   对应 GDD 8.3。目前先用普通窗口运行战斗系统，便于调试。

var _auto_battle: AutoBattle


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# 挂载自动挂机战斗模块
	_auto_battle = AutoBattle.new()
	_auto_battle.name = "AutoBattle"
	_auto_battle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_auto_battle)

	_setup_quit_button()


## 创建固定在右上角的「退出」按钮（无边框窗口阶段将承担退出功能）
func _setup_quit_button() -> void:
	var quit_button := Button.new()
	quit_button.name = "QuitButton"
	quit_button.text = "退出"

	# 使用锚点固定在右上角，避免与战斗模块底部的按钮重叠
	quit_button.anchor_left = 1.0
	quit_button.anchor_top = 0.0
	quit_button.anchor_right = 1.0
	quit_button.anchor_bottom = 0.0
	quit_button.offset_left = -96.0
	quit_button.offset_top = 16.0
	quit_button.offset_right = -16.0
	quit_button.offset_bottom = 48.0

	quit_button.pressed.connect(_on_quit_pressed)
	add_child(quit_button)


func _on_quit_pressed() -> void:
	get_tree().quit()
