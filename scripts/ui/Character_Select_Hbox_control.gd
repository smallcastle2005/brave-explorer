class_name CharacterSelectHboxControl
extends HBoxContainer
## 角色选择横向容器（四角色均分 1024px 版本）。
##
## 布局规则（对齐用户需求：4 个角色 + 同等间距 + 占满 1024 长度）：
##   - 容器总宽固定 1024px
##   - 最左 24px 内边距 / 最右 24px 内边距
##   - 4 个按钮之间各 24px 间隔
##   - 剩余宽度由 4 个角色按钮**平均分**，每个按钮会自动变成正方形（高=宽）
##
## 算一下：1024 - 24(左) - 24(右) - 24*3(3 个间隔) = 1024 - 144 = 880
##         每个按钮 880/4 = 220 → 角色卡片 220 × 220
## 后续若按钮不是 4 个，剩余宽度也会按按钮个数重新均分。

## 横向容器总长度（用户要求 1024）
const TOTAL_WIDTH := 1024.0
## 卡片高度（与均分宽度接近，形成正方形卡片）
const CARD_HEIGHT := 220.0
## 所有相邻子节点之间的间距
const ITEM_SPACING := 24.0
## 容器左侧内边距
const LEFT_PADDING := 24.0
## 容器右侧内边距
const RIGHT_PADDING := 24.0
## 用于识别左右占位 spacer 节点的 group，避免重复添加 / 被当成角色按钮
const SPACER_GROUP := "_character_select_hbox_spacer"


func _ready() -> void:
	_apply_layout()
	# 用户在编辑器里动态增删子节点也立即重新布局
	child_entered_tree.connect(_on_child_changed)
	child_exiting_tree.connect(_on_child_changed)


func _apply_layout() -> void:
	# 1. 统一子节点间距
	add_theme_constant_override("separation", int(ITEM_SPACING))

	# 2. 容器总宽固定 1024，高度固定 220
	custom_minimum_size = Vector2(TOTAL_WIDTH, CARD_HEIGHT)

	# 3. 清理之前可能残留的旧 spacer（避免重复添加导致越来越宽）
	for s in get_tree().get_nodes_in_group(SPACER_GROUP):
		if is_instance_valid(s) and s.get_parent() == self:
			remove_child(s)
			s.queue_free()

	# 4. 左 / 右各放一个占位 spacer（空 Control）撑开左右 24px 内边距。
	#    顺序：左 spacer 先 add → move 到 0（最前），角色按钮在中间，右 spacer 最后 add。
	var left_spacer := Control.new()
	left_spacer.custom_minimum_size = Vector2(LEFT_PADDING, 0.0)
	left_spacer.add_to_group(SPACER_GROUP)
	left_spacer.set_meta("hbox_private", true)
	add_child(left_spacer)
	move_child(left_spacer, 0)

	var right_spacer := Control.new()
	right_spacer.custom_minimum_size = Vector2(RIGHT_PADDING, 0.0)
	right_spacer.add_to_group(SPACER_GROUP)
	right_spacer.set_meta("hbox_private", true)
	add_child(right_spacer)

	# 5. 遍历子节点：spacer 不参与拉伸，角色按钮均分剩余宽度并撑满高度
	for child in get_children():
		if child.is_in_group(SPACER_GROUP):
			child.size_flags_horizontal = 0
			continue
		child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		child.size_flags_vertical = Control.SIZE_EXPAND_FILL
		child.custom_minimum_size = Vector2(0, CARD_HEIGHT)


func _on_child_changed(_node: Node) -> void:
	# 忽略 spacer 自身增删触发的信号，防止无限循环
	if _node.is_in_group(SPACER_GROUP):
		return
	_apply_layout()
