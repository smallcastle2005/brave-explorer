class_name CharacterSelect
extends Control
## 角色选择页 — 纯「逻辑胶水」版本。
##
## UI 组件全部由你在编辑器里摆好（Label、HBoxContainer、TextureButton、Button 等），
## 本脚本只负责：
##   1. 在检查器里接收你拖进来的节点引用（@export）
##   2. 扫描 CharacterSelectHboxControl 里所有 CharacterSelectCharacterButton 子节点
##   3. 管理互斥选中（同一时间只高亮一个角色）
##   4. 绑定「开始游戏」按钮，点击时把选中的 character_id 通过 GameManager 传入战斗场景
##
## 推荐用法（在 Godot 编辑器中操作）：
##   1. 在这个场景里摆好：
##        └─ CharacterSelect（Control，挂本脚本）
##              ├─ TitleLabel（Label，文本="选择你的角色"，可选）
##              ├─ StatusLabel（Label，文本=""，可选）
##              ├─ CharacterHBox（CharacterSelectHboxControl，挂 ui/Character_Select_Hbox_control.gd）
##              │    ├─ StarlingBtn（CharacterSelectCharacterButton，挂 ui/Character_Select_Charcaterbutton.gd）
##              │    │     检查器里填 Character Id = "Starling"，并拖入 Normal 贴图
##              │    └─ <以后再加别的角色按钮...>
##              └─ StartButton（Button，文本="开始游戏"）
##   2. 选中 CharacterSelect 根节点，检查器里把 TitleLabel / StatusLabel / CharacterHBox / StartButton
##      分别拖进对应 @export 槽位。
##   3. 按钮角色 id（Starling / 后续角色）要与 auto_battle.gd 里 PRESETS 字典的 key 保持一致。

## 标题（可选，不拖也不影响）
@export var title_label: Label
## 选中状态提示（可选，不拖则不更新文字）
@export var status_label: Label
## 装着所有角色按钮的容器（必拖：CharacterSelectHboxControl 或 HBoxContainer 都行）
@export var character_hbox: Control
## 「开始游戏」按钮（必拖）
@export var start_button: Button

var _buttons: Array[CharacterSelectCharacterButton] = []
var _current_selected_id: String = ""


func _ready() -> void:
	_ensure_required_refs()
	_collect_character_buttons()
	if start_button != null:
		start_button.pressed.connect(_on_start_pressed)
	# 角色按钮可能是在编辑器里就放好的，也可能是之后运行时加的：
	# 订阅容器的 child_entered_tree 保证两者都能连上
	if character_hbox != null:
		character_hbox.child_entered_tree.connect(_on_hbox_child_entered)
	_refresh_start_button_state()


# ---------- 初始化工具 ----------
func _ensure_required_refs() -> void:
	# 只对"必须要有"的节点做断言式提示，方便你在编辑器里一眼看出漏接
	if start_button == null:
		push_warning("Character_Select.gd：start_button 还没在检查器里拖入")
	if character_hbox == null:
		push_warning("Character_Select.gd：character_hbox 还没在检查器里拖入")


# 把 hbox 下已经存在的 CharacterSelectCharacterButton 全部登记
func _collect_character_buttons() -> void:
	if character_hbox == null:
		return
	for child in character_hbox.get_children():
		_register_button_if_match(child)


func _on_hbox_child_entered(node: Node) -> void:
	_register_button_if_match(node)


func _register_button_if_match(node: Node) -> void:
	if node is CharacterSelectCharacterButton:
		_buttons.append(node)
		node.selected.connect(_on_character_button_selected)


# ---------- 互斥选中 ----------
func _on_character_button_selected(p_character_id: String) -> void:
	_current_selected_id = p_character_id
	for b in _buttons:
		b.set_selected(b.character_id == p_character_id)
	_refresh_start_button_state()


func _refresh_start_button_state() -> void:
	var has_selection := _current_selected_id != ""
	if start_button != null:
		start_button.disabled = not has_selection
	if status_label != null:
		if has_selection:
			status_label.text = "已选择：%s（点击开始游戏进入战斗）" % _current_selected_id
		else:
			status_label.text = "请先点击角色再开始游戏"


# ---------- 开始游戏 ----------
func _on_start_pressed() -> void:
	if _current_selected_id == "":
		return
	# 把选中角色 id 交给 GameManager autoload 保存；
	# 战斗场景 auto_battle.gd 会从 GameManager.selected_character_id 读取。
	GameManager.enter_battle(_current_selected_id)
