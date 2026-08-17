class_name Combatant
extends RefCounted
## 战斗单位的运行时状态：封装一份属性数据 + 当前血量，负责受击、治疗与死亡判断。
## 注意：这里只保存"数值状态"，不包含任何显示逻辑；显示由战斗模块的 UI 负责。

## 单位的基础属性（CombatStats 资源）
var stats: CombatStats

## 当前生命值
var current_hp: int


func _init(p_stats: CombatStats) -> void:
    stats = p_stats
    current_hp = stats.max_hp


## 受到伤害，返回剩余血量
func take_damage(amount: int) -> int:
    current_hp = maxi(0, current_hp - amount)
    return current_hp


## 恢复生命（不超过上限）
func heal(amount: int) -> void:
    current_hp = mini(stats.max_hp, current_hp + amount)


## 是否死亡
func is_dead() -> bool:
    return current_hp <= 0
