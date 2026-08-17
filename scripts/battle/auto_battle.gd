class_name AutoBattle
extends Control
## 自动挂机战斗模块（最基本版本）。
##
## 职责：
##   1. 驱动「勇者 vs 怪物」的自动攻击循环（双方按各自攻击间隔互相攻击）
##   2. 维护血量、经验与战斗日志
##   3. 用代码构建战斗 UI（名称、血条、日志、按钮）
##
## 图片素材约定：
##   所有图片通过下方 @export 变量预留接口，暂不赋具体图片、也不用色块占位。
##   后续把图片放入 assets/sprites 对应文件夹后，在检查器中拖入即可。

# ===== 图片素材接口（预留，后续在检查器拖入对应图片） =====
## 勇者图片 → 建议放入 assets/sprites/characters/
@export var hero_texture: Texture2D
## 怪物图片 → 建议放入 assets/sprites/monsters/
@export var monster_texture: Texture2D
## 子弹 / 攻击特效图片（挂机版暂未使用，先预留接口）→ assets/sprites/projectiles/
@export var projectile_texture: Texture2D

# ===== 属性数据接口（预留，可后续用 JSON / .tres 覆盖） =====
## 勇者属性（为空时使用代码内置默认值）
@export var hero_stats: CombatStats
## 怪物属性模板（每次刷新怪物都基于它生成）
@export var monster_stats: CombatStats

# ===== 角色数据来源说明 =====
## 角色选择页选中后，GameManager.enter_battle(id) 会把对应的 CharacterProfile
## 资源存进 GameManager.selected_character。
## 本场景在 _ready 时通过 _apply_selected_character_from_game_manager() 读取
## 该 profile 的 base_stats / portrait，赋给 hero_stats / hero_texture。
## 不再有 PRESETS 查表代码 —— 数据源单一在 res://data/characters/*.tres。

# ===== 内部运行状态 =====
var _hero: Combatant
var _monster: Combatant
var _hero_attack_timer: Timer
var _monster_attack_timer: Timer
var _total_exp: int = 0
var _battle_stopped: bool = false

# ===== UI 节点引用 =====
var _hero_name_label: Label
var _monster_name_label: Label
var _hero_hp_bar: ProgressBar
var _monster_hp_bar: ProgressBar
var _exp_label: Label
var _log: RichTextLabel

# 精灵图显示尺寸（图片未赋值时该区域为空白，不影响布局）
const _HERO_SPRITE_SIZE := Vector2(96.0, 96.0)
const _MONSTER_SPRITE_SIZE := Vector2(96.0, 96.0)


func _ready() -> void:
	# 1. 从 GameManager.selected_character（CharacterProfile）加载选中角色的属性 + 贴图。
	#    只有当检查器没手动配置 hero_stats / hero_texture 时才覆盖，
	#    这样在编辑器单独调 auto_battle.tscn 时依然能直接跑。
	_apply_selected_character_from_game_manager()

	# 2. 属性未在检查器配置时，用内置默认值兜底，保证场景可独立运行
	if hero_stats == null:
		hero_stats = _make_default_hero_stats()
	if monster_stats == null:
		monster_stats = _make_default_monster_stats()

	_build_ui()
	_create_timers()
	_start_battle()


# ----- 根据 GameManager.selected_character（CharacterProfile 资源）加载角色属性 & 贴图 -----
func _apply_selected_character_from_game_manager() -> void:
	# 只有在 GameManager autoload 存在时才去读；独立打开本场景不会崩
	var profile: CharacterProfile = null
	if get_node_or_null("/root/GameManager") != null:
		profile = GameManager.selected_character
	# 没选中角色（独立调试本场景时常见），交给后续 _make_default_hero_stats 兜底
	if profile == null:
		return

	# 若检查器里没手动配置 hero_stats，就用 profile.base_stats（已是 CombatStats 资源）
	# 检查器已配置的情况下尊重配置，允许调试覆盖。
	if hero_stats == null and profile.base_stats != null:
		hero_stats = profile.base_stats

	# 贴图同理：检查器没拖的话，用 profile.portrait
	if hero_texture == null and profile.portrait != null:
		hero_texture = profile.portrait


# ----- 默认数据（仅用于未配置时的兜底，正式数值请通过检查器 / JSON / .tres 覆盖） -----
func _make_default_hero_stats() -> CombatStats:
	var s := CombatStats.new()
	s.display_name = "勇者"
	s.level = 1
	s.max_hp = 120
	s.attack = 20
	s.defense = 10
	s.crit_chance = 0.10
	s.crit_multiplier = 1.6
	s.attack_interval = 1.0
	s.exp_reward = 0
	return s


func _make_default_monster_stats() -> CombatStats:
	var s := CombatStats.new()
	s.display_name = "史莱姆"
	s.level = 1
	s.max_hp = 80
	s.attack = 8
	s.defense = 4
	s.crit_chance = 0.03
	s.crit_multiplier = 1.5
	s.attack_interval = 1.4
	s.exp_reward = 15
	return s


# ----- UI 构建 -----
func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var root := VBoxContainer.new()
	root.name = "CombatLayout"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	# 怪物展示区
	var monster_refs := _build_unit_box("MonsterBox", monster_texture, _MONSTER_SPRITE_SIZE)
	_monster_name_label = monster_refs["name_label"]
	_monster_hp_bar = monster_refs["hp_bar"]
	root.add_child(monster_refs["box"])

	# 战斗日志
	_log = RichTextLabel.new()
	_log.name = "BattleLog"
	_log.scroll_following = true
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log.custom_minimum_size = Vector2(0, 140)
	root.add_child(_log)

	# 经验显示
	_exp_label = Label.new()
	_exp_label.name = "ExpLabel"
	_exp_label.text = "经验：0"
	root.add_child(_exp_label)

	# 勇者展示区
	var hero_refs := _build_unit_box("HeroBox", hero_texture, _HERO_SPRITE_SIZE)
	_hero_name_label = hero_refs["name_label"]
	_hero_hp_bar = hero_refs["hp_bar"]
	root.add_child(hero_refs["box"])

	# 按钮区
	var button_box := HBoxContainer.new()
	button_box.name = "Buttons"
	button_box.add_theme_constant_override("separation", 8)
	root.add_child(button_box)

	var restart_button := Button.new()
	restart_button.name = "RestartButton"
	restart_button.text = "重新开始"
	restart_button.pressed.connect(_on_restart_pressed)
	button_box.add_child(restart_button)


## 构建一个「单位展示区」：图片 + 名称 + 血条，返回节点引用字典
func _build_unit_box(box_name: String, texture: Texture2D, sprite_size: Vector2) -> Dictionary:
	var box := HBoxContainer.new()
	box.name = box_name
	box.add_theme_constant_override("separation", 8)

	# 图片承载节点：未赋值图片时显示为空，不出现占位色块
	var sprite := TextureRect.new()
	sprite.name = "Sprite"
	sprite.texture = texture
	sprite.custom_minimum_size = sprite_size
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	box.add_child(sprite)

	var info := VBoxContainer.new()
	info.name = "Info"
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(info)

	var name_label := Label.new()
	name_label.name = "NameLabel"
	info.add_child(name_label)

	var hp_bar := ProgressBar.new()
	hp_bar.name = "HpBar"
	hp_bar.show_percentage = false
	hp_bar.custom_minimum_size = Vector2(0, 16)
	info.add_child(hp_bar)

	return {
		"box": box,
		"name_label": name_label,
		"hp_bar": hp_bar,
		"sprite": sprite,
	}


# ----- 战斗流程 -----
func _create_timers() -> void:
	_hero_attack_timer = Timer.new()
	_hero_attack_timer.name = "HeroAttackTimer"
	_hero_attack_timer.one_shot = false
	_hero_attack_timer.timeout.connect(_on_hero_attack)
	add_child(_hero_attack_timer)

	_monster_attack_timer = Timer.new()
	_monster_attack_timer.name = "MonsterAttackTimer"
	_monster_attack_timer.one_shot = false
	_monster_attack_timer.timeout.connect(_on_monster_attack)
	add_child(_monster_attack_timer)


func _start_battle() -> void:
	_battle_stopped = false
	_total_exp = 0
	_hero = Combatant.new(hero_stats)

	# 同步攻击间隔（属性可能在检查器中调整过）
	_hero_attack_timer.wait_time = hero_stats.attack_interval
	_monster_attack_timer.wait_time = monster_stats.attack_interval

	_append_log("战斗开始：%s Lv.%d" % [hero_stats.display_name, hero_stats.level])
	_spawn_monster()

	_hero_attack_timer.start()
	_monster_attack_timer.start()
	_refresh_hud()


func _spawn_monster() -> void:
	_monster = Combatant.new(monster_stats)
	_append_log("新的怪物出现了：%s Lv.%d" % [monster_stats.display_name, monster_stats.level])


func _on_hero_attack() -> void:
	if _battle_stopped or _monster == null or _monster.is_dead():
		return

	var result := DamageCalculator.calculate(
		hero_stats.attack,
		monster_stats.defense,
		1.0,
		hero_stats.crit_chance,
		hero_stats.crit_multiplier
	)
	_monster.take_damage(result["damage"])
	_refresh_hud()

	var crit_text := "（暴击！）" if result["crit"] else ""
	_append_log("勇者攻击 %s，造成 %d 点伤害%s" % [monster_stats.display_name, result["damage"], crit_text])

	if _monster.is_dead():
		_on_monster_defeated()


func _on_monster_attack() -> void:
	if _battle_stopped or _hero == null or _hero.is_dead():
		return

	var result := DamageCalculator.calculate(
		monster_stats.attack,
		hero_stats.defense,
		1.0,
		monster_stats.crit_chance,
		monster_stats.crit_multiplier
	)
	_hero.take_damage(result["damage"])
	_refresh_hud()

	var crit_text := "（暴击！）" if result["crit"] else ""
	_append_log("怪物攻击勇者，造成 %d 点伤害%s" % [result["damage"], crit_text])

	if _hero.is_dead():
		_on_hero_defeated()


func _on_monster_defeated() -> void:
	var exp_gained: int = monster_stats.exp_reward
	_total_exp += exp_gained
	_append_log("击败了 %s！获得 %d 点经验" % [monster_stats.display_name, exp_gained])

	# 刷新下一只怪物，继续挂机
	_spawn_monster()
	_refresh_hud()


func _on_hero_defeated() -> void:
	_battle_stopped = true
	_hero_attack_timer.stop()
	_monster_attack_timer.stop()
	_append_log("勇者战败，挂机已停止。点击「重新开始」重试。")
	_refresh_hud()


func _on_restart_pressed() -> void:
	_hero_attack_timer.stop()
	_monster_attack_timer.stop()
	_log.clear()
	_append_log("—— 重新开始 ——")
	_start_battle()


# ----- 显示刷新 -----
func _refresh_hud() -> void:
	if _hero != null:
		_hero_name_label.text = "%s Lv.%d  HP %d/%d" % [
			hero_stats.display_name, hero_stats.level, _hero.current_hp, hero_stats.max_hp
		]
		_hero_hp_bar.max_value = hero_stats.max_hp
		_hero_hp_bar.value = _hero.current_hp

	if _monster != null:
		_monster_name_label.text = "%s Lv.%d  HP %d/%d" % [
			monster_stats.display_name, monster_stats.level, _monster.current_hp, monster_stats.max_hp
		]
		_monster_hp_bar.max_value = monster_stats.max_hp
		_monster_hp_bar.value = _monster.current_hp

	_exp_label.text = "经验：%d" % _total_exp


func _append_log(text: String) -> void:
	_log.append_text(text + "\n")
