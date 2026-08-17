class_name CombatStats
extends Resource
## 战斗单位的基础属性数据。
## 作为可复用的数据载体：既可以在检查器中手动配置，也可以后续由 JSON / .tres 资源加载覆盖。
## 对应 GDD 4.1「角色基础属性」。

## 显示名称（如"勇者""史莱姆"）
@export var display_name: String = "未命名"

## 等级
@export var level: int = 1

## 最大生命值
@export var max_hp: int = 100

## 攻击力
@export var attack: int = 10

## 防御力
@export var defense: int = 5

## 暴击率（0~1，例如 0.05 表示 5%）
@export_range(0.0, 1.0, 0.01) var crit_chance: float = 0.05

## 暴击伤害系数（暴击时伤害乘以该系数）
@export var crit_multiplier: float = 1.5

## 攻击间隔（秒）
@export var attack_interval: float = 1.0

## 被击败时给予对手的经验值（主要用于怪物掉落）
@export var exp_reward: int = 10
