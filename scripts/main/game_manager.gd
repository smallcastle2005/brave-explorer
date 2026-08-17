extends Node
## 全局游戏管理器（Autoload 单例，跨场景一直存在）。
##
## 注意：不写 `class_name GameManager`。
##   因为 project.godot 里 [autoload] 已经用键名 "GameManager" 把这个脚本注册成全局单例，
##   脚本里再写 class_name GameManager 会与 autoload 全局名冲突，报：
##   "Parser Error: Class 'GameManager' hides an autoload singleton."
##
## 用途：
##   1. 维护角色数据库（character_database）：启动时扫描 res://data/characters/ 下所有 .tres
##   2. 保存角色选择页选中的 CharacterProfile 资源（selected_character）
##      同时保留兼容性字符串字段 selected_character_id，供旧调用方使用
##   3. 提供切换场景的统一入口
##   4. 后续关卡、存档、金币等全局数据都可以挂到这里

## 角色数据目录（所有角色 .tres 文件放这里）
const CHARACTER_DATA_DIR := "res://data/characters/"

## 当前主场景：角色选择
const CHARACTER_SELECT_PATH := "res://scenes/main/Character_Select.tscn"
## 进入战斗的场景：自动挂机战斗
const BATTLE_PATH := "res://scenes/battle/auto_battle.tscn"

## 角色数据库：启动时从 CHARACTER_DATA_DIR 加载所有 CharacterProfile .tres 文件
var character_database: Array[CharacterProfile] = []

## 玩家当前选中的角色（CharacterProfile 资源，跨场景一直存在）。
## 战斗、技能、属性、剧情等所有系统都从这里读取角色信息。
var selected_character: CharacterProfile = null

## 兼容性字段：旧的调用方（Character_Select.gd / BeginButton.gd / 旧 auto_battle.gd）
## 仍以 character_id 字符串交互，这里同步保存 id。
## 新代码请优先使用 selected_character 资源本身。
var selected_character_id: String = ""


func _ready() -> void:
	_load_character_database()


# ========== 角色数据库加载 ==========
## 扫描 CHARACTER_DATA_DIR 下所有 .tres 文件，作为 CharacterProfile 加载进 character_database。
## 加新角色只需把 .tres 文件丢进该目录，无需改任何代码。
func _load_character_database() -> void:
	character_database.clear()
	var dir := DirAccess.open(CHARACTER_DATA_DIR)
	if dir == null:
		push_warning("GameManager: 角色数据目录不存在或无法打开：%s" % CHARACTER_DATA_DIR)
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.get_extension() == "tres":
			var full_path: String = CHARACTER_DATA_DIR + file_name
			var res: Resource = load(full_path)
			if res is CharacterProfile:
				character_database.append(res as CharacterProfile)
			else:
				push_warning("GameManager: 跳过非 CharacterProfile 的 .tres 文件：%s" % full_path)
		file_name = dir.get_next()
	dir.list_dir_end()


## 根据 character_id 在 character_database 中查找对应的 CharacterProfile。
## 找不到返回 null。
func get_profile_by_id(p_id: String) -> CharacterProfile:
	if p_id.is_empty():
		return null
	for profile in character_database:
		if profile != null and profile.character_id == p_id:
			return profile
	return null


# ========== 场景切换 ==========
## 角色选择页调用：点击「开始游戏」时把选中的角色 id 存下来，
## 同步查表填充 selected_character，然后切到战斗场景。
## 保持 String 参数签名，向后兼容现有 Character_Select.gd / BeginButton 调用方。
func enter_battle(p_character_id: String) -> void:
	selected_character_id = p_character_id
	selected_character = get_profile_by_id(p_character_id)
	if selected_character == null:
		push_warning("GameManager: 未在 character_database 找到角色 id=%s，selected_character 将为空" % p_character_id)
	get_tree().change_scene_to_file(BATTLE_PATH)


## 从战斗场景返回角色选择（后续可用于「重新选择角色」）。
func back_to_character_select() -> void:
	selected_character_id = ""
	selected_character = null
	get_tree().change_scene_to_file(CHARACTER_SELECT_PATH)
