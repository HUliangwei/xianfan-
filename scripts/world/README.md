# World 世界系统

## 当前职责

World.gd 是全游戏门面代理，负责：
- 世界状态管理
- 时间推进
- 大地图移动
- 发现视野
- 地点查询
- NPC 位置
- 月度结算入口
- 世界初始化
- 兼容门面（旧代码通过 World 访问各种系统服务）

## 迁移计划

`scripts/world/` 中大量文件不属于 World 职责，需要逐步迁移到对应系统目录。
迁移规则详见 [WORLD_MIGRATION_RULES.md](./WORLD_MIGRATION_RULES.md)。

## 当前文件清单

### 保留在 World 的文件
- `world_init_system.gd` — 世界初始化
- `world_query_service.gd` — 世界查询
- `month_settle_system.gd` — 月度结算入口
- `game_event_service.gd` — 游戏事件
- `sanguo_event_system.gd` — 三国事件
- `life_cycle_system.gd` — 生命周期（年龄/死亡）
- `world.gd`（autoloads/）— 世界门面

### 需要迁移的文件
| 文件 | 目标目录 | 目标文件 |
|---|---|---|
| `appearance_system.gd` | `scripts/character/` | 与已有文件合并 |
| `npc_service.gd` | `scripts/character/` | 与已有文件合并 |
| `pet_system.gd` | `scripts/companions/` | `pet_system.gd` |
| `soldier_system.gd` | `scripts/military/soldiers/` | `soldier_system.gd` |
| `inventory_service.gd` | `scripts/economy/inventory/` | `inventory_service.gd` |
| `trade_service.gd` | `scripts/economy/trade/` | `trade_service.gd` |
| `auction_system.gd` | `scripts/economy/auction/` | `auction_system.gd` |
| `industry_service.gd` | `scripts/economy/industry/` | `industry_service.gd` |
| `industry_system.gd` | `scripts/economy/industry/` | `industry_system.gd` |
| `kingdom_service.gd` | `scripts/kingdom/` | `kingdom_service.gd` |
| `diplomacy_system.gd` | `scripts/kingdom/` | `diplomacy_system.gd` |
| `ai_config_system.gd` | `scripts/foundation/core_features/api_settings/` | `ai_config_system.gd` |
| `caravan_system.gd` | `scripts/economy/caravan/` | `caravan_system.gd` |
| `economy_bridge.gd` | `scripts/economy/` | `economy_bridge.gd` |

## 禁止

- 不要在 world/ 中新增非 World 职责的业务文件
- 新业务必须进入对应系统目录
