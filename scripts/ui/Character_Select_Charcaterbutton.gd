class_name CharacterSelectCharacterButton
extends TextureButton
## 角色选择卡片按钮 — 负责「选中高亮」、「发出角色 id」和「图片居中缩放显示」。
##
## 贴图缩放由脚本自动控制：
##   - ignore_texture_size = true               忽略贴图原始尺寸
##   - stretch_mode = KEEP_ASPECT_CENTERED      等比缩放并居中显示
## 按钮的最终尺寸由 HBoxContainer 容器通过 SIZE_EXPAND_FILL 均分决定。

@export var character_id: String = "Starling"
signal selected(p_character_id: String)

# 选中 / 未选中 视觉
const IDLE_TINT := Color(0.72, 0.72, 0.72, 1.0)
const SELECTED_TINT := Color(1.0, 1.0, 1.0, 1.0)
const SELECTED_BORDER_COLOR := Color(0.96, 0.78, 0.26, 1.0)
const SELECTED_BORDER_WIDTH := 3.0

var _is_selected: bool = false


func _ready() -> void:
	ignore_texture_size = true
	stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	pressed.connect(_on_self_pressed)
	_apply_selected_visual(_is_selected)


func set_selected(p_value: bool) -> void:
	_is_selected = p_value
	_apply_selected_visual(_is_selected)


func is_selected() -> bool:
	return _is_selected


func _on_self_pressed() -> void:
	set_selected(true)
	selected.emit(character_id)


func _apply_selected_visual(p_selected: bool) -> void:
	self_modulate = SELECTED_TINT if p_selected else IDLE_TINT
	queue_redraw()


# 选中时画一圈金色描边；不参与任何贴图显示逻辑
func _draw() -> void:
	if _is_selected:
		draw_rect(
			Rect2(Vector2.ZERO, size).grow(-SELECTED_BORDER_WIDTH * 0.5),
			SELECTED_BORDER_COLOR,
			false,
			SELECTED_BORDER_WIDTH
		)
