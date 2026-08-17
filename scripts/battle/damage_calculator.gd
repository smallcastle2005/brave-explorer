class_name DamageCalculator
## 伤害计算器：集中维护 GDD 3.2 中的伤害公式，便于后续统一调整数值。
## 所有伤害计算都应走这里，避免各处重复写公式导致数值不一致。

## 计算一次攻击的最终伤害。
## 公式：最终伤害 = (攻击力 * 攻击力 / 防御力) * 技能倍率 * (暴击 ? 暴击伤害系数 : 1)
## 返回 Dictionary：
##   "damage" : int  最终伤害（已取整，且至少 1 点）
##   "crit"   : bool 是否暴击
static func calculate(
    attack: int,
    defense: int,
    skill_multiplier: float = 1.0,
    crit_chance: float = 0.0,
    crit_multiplier: float = 1.5
) -> Dictionary:
    # 防御力至少按 1 计算，避免除零
    var safe_defense: float = maxf(float(defense), 1.0)
    var base_damage: float = float(attack * attack) / safe_defense

    # 判定暴击
    var is_crit: bool = randf() < crit_chance
    var final_damage: float = base_damage * skill_multiplier
    if is_crit:
        final_damage *= crit_multiplier

    # 向下取整，且保证至少造成 1 点伤害
    var final_int: int = maxi(1, int(floor(final_damage)))
    return { "damage": final_int, "crit": is_crit }
