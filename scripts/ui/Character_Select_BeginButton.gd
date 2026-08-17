class_name CharacterSelectBeginButton
extends Button
## 角色选择页的「开始游戏」按钮。
##
## 职责（只做三件事，不碰别的）：
##   1. 监听一组角色按钮（CharacterSelectCharacterButton）的 selected 信号
##   2. 没有任何角色被选中时，按钮 disabled = true，无法点击
##   3. 点击时把选中的角色 id 交给 GameManager.enter_battle(id)，切到战斗场景
##
## 检查器用法：
##   把场景里所有 CharacterSelectCharacterButton 拖到下面的
##   `Character Buttons` 数组里（顺序无所谓，4 个就拖 4 个）。

## 角色按钮列表：在检查器里把所有可选角色按钮拖进来
@export var character_buttons: Array[CharacterSelectCharacterButton] = []

# 当前已选中的角色 id（空 = 没选）
var _selected_id: String = ""


func _ready() -> void:
	disabled = true  # 初始：没有角色被选中，按钮不可点
	text = "开始游戏"

	# 监听每个角色按钮的 selected 信号
	for btn in character_buttons:
		if btn != null:
			btn.selected.connect(_on_character_selected)


# 某个角色按钮被点击选中时触发
func _on_character_selected(p_character_id: String) -> void:
	_selected_id = p_character_id
	disabled = false  # 有选中了 → 启用「开始游戏」


func _pressed() -> void:
	# 防御性：理论上 disabled=true 时不会触发，但再判一次更稳
	if _selected_id.is_empty():
		return
	GameManager.enter_battle(_selected_id)
