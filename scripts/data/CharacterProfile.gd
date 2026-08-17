class_name CharacterProfile
extends Resource
## 角色定义 — 整个游戏关于「某个角色是什么」的单一数据源（Single Source of Truth）。
##
## 每个角色 = 一个 .tres 文件，放在 res://data/characters/ 下（如 starling.tres）。
## 战斗、技能、属性、剧情等所有系统都通过 GameManager.selected_character 读取本资源，
## 不再各自维护「id → 属性」的查表代码。
##
## 加新角色流程：
##   1. 在 res://data/characters/ 新建一个 .tres 文件（右键 → New Resource → CharacterProfile）
##   2. 在检查器里填 character_id / display_name / portrait / base_stats
##   3. 在角色选择场景里复制一个现有角色按钮，改 character_id 即可
##   4. 所有系统（战斗、技能等）自动通过 GameManager 读取新角色，零代码改动

## 唯一标识，必须全局唯一（如 "Starling"）。角色按钮的 character_id 字段必须与之一致。
@export var character_id: String = ""

## 显示名（用于战斗日志、UI 标题等）
@export var display_name: String = ""

## 角色立绘贴图（角色选择页 + 战斗场景共用）
@export var portrait: Texture2D

## 战斗基础属性（HP / 攻防 / 暴击 / 攻速），复用项目已有的 CombatStats
@export var base_stats: CombatStats

## 技能列表（未来扩展，先占位为 Array；做技能系统时可改成 Array[SkillResource]）
@export var skills: Array = []

## 后续可继续 @export 添加（无需改动现有系统）：
##   - level_curve: LevelCurve        升级曲线
##   - starting_items: Array[Item]    初始装备
##   - voice_clips: Dictionary        配音
##   - ai_behavior: AIResource        AI 行为树
