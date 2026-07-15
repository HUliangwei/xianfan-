# Phase 0：当前文件树复核报告

> 生成时间：2026-06-27
> 原则：只读，不改代码

---

## 1. Foundation 缺失目录清单

根据《系统化架构与AI协作规范》第3节，Foundation 应有以下目录，但当前缺失：

| 缺失目录 | 当前状态 |
|---------|---------|
| `scripts/foundation/core_features/settings/README.md` | 目录不存在 |
| `scripts/foundation/core_features/developer/README.md` | 目录不存在 |
| `scripts/foundation/core_features/save_load/README.md` | 目录不存在 |
| `scripts/foundation/core_features/system_menu/README.md` | 目录不存在 |
| `scripts/foundation/core_features/feature_stub/README.md` | 目录不存在 |
| `scripts/foundation/core_features/accessibility/README.md` | 目录不存在 |
| `scripts/foundation/hud/` | 目录不存在 |
| `scripts/foundation/notice/` | 目录不存在 |
| `scripts/foundation/popup/` | 目录不存在 |
| `scripts/foundation/tooltip/` | 目录不存在 |

---

## 2. 业务系统缺失目录/说明文件

| 系统 | 目录状态 | README 状态 |
|------|---------|------------|
| `scripts/family/` | 存在（3个gd文件） | 缺失 |
| `scripts/intel/` | 存在（4个gd文件） | 缺失 |
| `scripts/save/` | 存在（3个gd文件） | 缺失 |
| `scripts/location/` | 存在（3个gd文件） | 缺失 |
| `scripts/companions/` | 存在（2个gd文件） | 缺失 |
| `scripts/cultivation/` | **目录不存在** | 缺失 |

---

## 3. scripts/world 中仍存在的业务文件清单

scripts/world 当前有 20 个 .gd 文件。其中以下文件在正式系统中已有对应副本，但 world 中仍保留原始业务逻辑（**非 wrapper**）：

| world 文件 | 正式系统目标位置 | 状态 |
|-----------|----------------|------|
| `appearance_system.gd` | `scripts/character/appearance_system.gd` | 重复，非 wrapper |
| `npc_service.gd` | `scripts/character/npc_service.gd` | 重复，非 wrapper |
| `pet_system.gd` | `scripts/companions/pet_system.gd` | 重复，非 wrapper |
| `soldier_system.gd` | `scripts/military/soldiers/soldier_system.gd` | 重复，非 wrapper |
| `inventory_service.gd` | `scripts/economy/inventory/inventory_service.gd` | 重复，非 wrapper |
| `trade_service.gd` | `scripts/economy/trade/trade_service.gd` | 重复，非 wrapper |
| `auction_system.gd` | `scripts/economy/auction/auction_system.gd` | 重复，非 wrapper |
| `industry_service.gd` | `scripts/economy/industry/industry_service.gd` | 重复，非 wrapper |
| `industry_system.gd` | `scripts/economy/industry/industry_system.gd` | 重复，非 wrapper |
| `month_settle_system.gd` | `scripts/economy/settlement/month_settle_system.gd` | 重复，非 wrapper |
| `kingdom_service.gd` | `scripts/kingdom/kingdom_service.gd` | 重复，非 wrapper |
| `diplomacy_system.gd` | `scripts/kingdom/diplomacy_system.gd` | 重复，非 wrapper |
| `ai_config_system.gd` | `scripts/foundation/core_features/api_settings/ai_config_system.gd` | 重复，非 wrapper |
| `caravan_system.gd` | `scripts/economy/caravan/caravan_system.gd` | 重复，非 wrapper |
| `economy_bridge.gd` | （无明确目标） | 仍保留 |
| `world_init_system.gd` | （World 职责） | 保留 |
| `world_query_service.gd` | （World 职责） | 保留 |
| `game_event_service.gd` | （World 职责） | 保留 |
| `life_cycle_system.gd` | （World 职责） | 保留 |
| `sanguo_event_system.gd` | （World 职责） | 保留 |

**结论**：world 中 14 个业务文件应迁移为 wrapper，但目前仍是原始业务逻辑。

---

## 4. scripts/character 与 scripts/world 重复文件清单

| 文件名 | world 路径 | character 路径 |
|-------|-----------|---------------|
| `appearance_system.gd` | `scripts/world/appearance_system.gd` | `scripts/character/appearance_system.gd` |
| `npc_service.gd` | `scripts/world/npc_service.gd` | `scripts/character/npc_service.gd` |

---

## 5. scripts/ui/controllers 仍被引用的文件清单

`main_screen.gd` 中预加载并引用了全部 26 个旧控制器：

```
family_tabs_controller.gd, family_business_controller.gd,
kingdom_tabs_controller.gd, kingdom_business_controller.gd,
market_controller.gd, main_map_controller.gd, location_scene_controller.gd,
npc_dialogue_controller.gd, npc_duel_controller.gd, npc_gift_controller.gd,
tavern_controller.gd, home_controller.gd, caravan_controller.gd,
main_menu_controller.gd, main_modal_controller.gd, intel_data_controller.gd,
intel_codex_controller.gd, intel_save_controller.gd, debug_controller.gd,
war_battle_ui_controller.gd, war_battle_logic_controller.gd,
war_battle_input_controller.gd, main_hud_controller.gd, main_ui_build_controller.gd
```

---

## 6. game_shell.gd action 处理分析

game_shell.gd 中已无直接 `open_page` 业务页面的代码。但 `_on_page_action` 仍处理了大量 action 映射：

- **UI 基础 action**（允许保留在 game_shell）：close, back, notice, popup, quit, system menu
- **已走 Foundation 的 action**：settings, save_load, env_settings, feature_audit, auction, industry, location_tax, location_warehouse, location_villages, player_home, soldier_recruit, npc_residence, blueprints, line_upgrade, butler_ai, pet_capture, family, kingdom, character, service_npc, location_service, location_garrison, location_info, military_transfer, team_transfer, caravan_guard
- **仍走 legacy 的 action**：locate_npc, locate_location, locate_caravan, new_game, debugger, village_production
- **直接显示 notification 的 action**：concept_detail, item_detail, martial_duel, wit_duel, gift, diplomacy

**结论**：game_shell 已大部分收口，但仍有部分 legacy 兼容和 notification 快捷处理。

---

## 7. UiPageRegistry 页面注册清单

当前注册页面 26 个：

| page_id | 场景路径 |
|---------|---------|
| character | scenes/ui/pages/character_page.tscn |
| team | scenes/ui/pages/team_page.tscn |
| inventory | scenes/ui/pages/inventory_page.tscn |
| pet | scenes/ui/pages/pet_page.tscn |
| task | scenes/ui/pages/task_page.tscn |
| market | scenes/ui/pages/market_page.tscn |
| auction | scenes/ui/pages/auction_page.tscn |
| industry | scenes/ui/pages/industry_page.tscn |
| caravan | scenes/ui/pages/caravan_page.tscn |
| family | scenes/ui/pages/family_page.tscn |
| kingdom | scenes/ui/pages/kingdom_page.tscn |
| intelligence/intel/codex | scenes/ui/pages/intel_page.tscn |
| system | scenes/ui/pages/system_page.tscn |
| settings | scenes/ui/pages/settings_page.tscn |
| game_environment_page | scenes/ui/pages/game_environment_page.tscn |
| save_load | scenes/ui/pages/save_load_page.tscn |
| chronicle | scenes/ui/pages/chronicle_page.tscn |
| war_battle | scenes/battle/war_battle_screen.tscn |
| service_npc | scenes/ui/pages/service_npc_panel.tscn |
| location_service | scenes/ui/pages/location_service_page.tscn |
| military_transfer | scenes/ui/pages/military_transfer_page.tscn |
| feature_stub | scenes/ui/pages/feature_stub_page.tscn |

---

## 8. implemented=true 但 page_id 未注册的功能清单

经检查所有 routes 文件：

| full_id | page_id | 注册状态 |
|---------|---------|---------|
| 全部 implemented=true 的功能 | - | **均已注册** |

无缺失。

---

## 9. route 有但 feature.json 缺失的功能清单

Routes 总计 38 个，feature.json 总计 38 个，**一一对应，无缺失**。

---

## 10. feature.json 有但 route 缺失的功能清单

**无缺失**，38 个 feature.json 都有对应 route。

---

## 11. Game Parameters 文件与页面可用性

| 文件/服务 | 状态 | 说明 |
|-----------|------|------|
| `default_game_params.json` | 存在且完整 | 包含全部 17 个规范参数 |
| `game_param_schema.json` | 存在 | 需要读取确认完整性 |
| `GameParamService` | 可用 | 支持 get/set/reset |
| `game_environment_page.tscn` | 存在 | 有对应 .gd 页面 |
| `game_environment_page.gd` | 存在且继承 UiPage | 支持显示、编辑、重置 |

---

## 12. 概念百科读取来源

`scripts/intel/intel_concept_service.gd` 明确从 `FeatureMetadataService` 读取 feature.json 数据，用于概念百科的"系统功能"分类展示。

同时仍保留硬编码的 `GAME_CONCEPTS` 用于非 feature.json 管理的游戏概念（如"武斗"、"智斗"、"求婚"等）。

**结论**：概念百科的"系统功能"分类已从 Feature Metadata 读取，符合规范。

---

## 13. 主要风险与问题汇总

| 优先级 | 问题 | 影响 | 建议处理 Phase |
|-------|------|------|--------------|
| 高 | Foundation 缺失 10 个规范子目录 | 架构不完整 | Phase 1 |
| 高 | 业务系统缺失 6 个 README | 职责不清晰 | Phase 2 |
| 高 | world 中 14 个业务文件未迁移为 wrapper | 重复逻辑，维护困难 | Phase 8-13 |
| 中 | main_screen.gd 仍引用全部 26 个旧 controller | 旧控制器未被冻结 | Phase 4 |
| 中 | game_shell 仍有 legacy 兼容和 notification 快捷处理 | 收口不彻底 | Phase 5 |
| 低 | cultivation 目录不存在 | 修仙系统无正式目录 | Phase 2 |

---

## 14. 结论

当前项目基础架构（Foundation、Routes、Feature Metadata、Game Parameters、UiPageRegistry）**已基本建立**，但存在以下核心缺口：

1. **目录结构不完整**：Foundation 子目录和业务系统 README 缺失。
2. **World 文件未迁移**：14 个业务文件仍保留原始逻辑，应改为 wrapper。
3. **Legacy 未冻结**：main_screen 和 controllers 仍需标记为 legacy。

建议按执行计划继续推进 **Phase 1-20**。
