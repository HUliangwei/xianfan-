# scripts/ui/controllers/ 目录说明

> 本目录存放旧版 UI 控制器，**已冻结**。
> 不允许新增业务，只允许兼容转发、deprecated 标记、Parse Error 修复。

---

## 冻结声明

```text
自 UI 迁移阶段开始，scripts/ui/controllers/ 目录进入冻结状态。

禁止：
- 新增控制器文件
- 新增业务逻辑
- 新增状态变量
- 新增对外接口

允许：
- 添加 deprecated 注释
- 修改为 compatibility wrapper
- 修复导致 Godot Parse Error 的语法问题
- 删除已被完全替代的 controller（需确认无引用）
```

---

## 当前控制器清单（25 个）

| 文件 | 职责 | 状态 | 替代方案 |
|------|------|------|---------|
| main_menu_controller.gd | 主菜单、底部导航、时间控制 | 兼容中 | Foundation + UiPage |
| main_hud_controller.gd | 顶部 HUD、信息栏 | 兼容中 | Foundation HUD |
| main_modal_controller.gd | 弹窗系统 | 兼容中 | PopupHost |
| main_ui_build_controller.gd | UI 构建 | 兼容中 | 各页面独立构建 |
| main_map_controller.gd | 大地图 | 兼容中 | World + 地图页面 |
| location_scene_controller.gd | 地点场景 | 兼容中 | Location 页面 |
| tavern_controller.gd | 酒馆交互 | 兼容中 | Tavern 页面 |
| home_controller.gd | 住宅/家园 | 兼容中 | Home 页面 |
| debug_controller.gd | 开发者调试 | 兼容中 | Developer 页面 |
| npc_dialogue_controller.gd | NPC 对话 | 兼容中 | Character 页面 |
| npc_duel_controller.gd | NPC 决斗 | 兼容中 | Character 页面 |
| npc_gift_controller.gd | NPC 送礼 | 兼容中 | Character 页面 |
| market_controller.gd | 市场交易 | 兼容中 | MarketPage |
| caravan_controller.gd | 商队 | 兼容中 | CaravanPage |
| intel_data_controller.gd | 情报数据 | 兼容中 | IntelPage |
| intel_codex_controller.gd | 图鉴 | 兼容中 | IntelPage |
| intel_save_controller.gd | 存读档 | 兼容中 | SaveLoadPage |
| kingdom_business_controller.gd | 王国业务 | 兼容中 | KingdomPage |
| kingdom_tabs_controller.gd | 王国标签 | 兼容中 | KingdomPage |
| family_business_controller.gd | 家族业务 | 兼容中 | FamilyPage |
| family_tabs_controller.gd | 家族标签 | 兼容中 | FamilyPage |
| war_battle_ui_controller.gd | 战争 UI | 兼容中 | WarBattle 页面 |
| war_battle_logic_controller.gd | 战争逻辑 | 兼容中 | WarBattle 页面 |
| war_battle_input_controller.gd | 战争输入 | 兼容中 | WarBattle 页面 |
| location_service_controller.gd | 地点服务 | 兼容中 | LocationServicePage |

---

## 退场流程

### Step 1: 标记 deprecated

在文件头部添加：
```gdscript
# Deprecated compatibility wrapper.
# 本控制器已被 UiPage 替代，仅保留兼容转发。
# 不要在本文件中新增业务逻辑。
```

### Step 2: 改为 thin wrapper

将业务逻辑迁移到对应的 UiPage 或 Service 后，Controller 只保留转发：

```gdscript
# Deprecated compatibility wrapper.
static func some_old_method(ctx, arg1, arg2):
    # 转发到新页面或 Service
    NewPage.some_method(arg1, arg2)
```

### Step 3: 解除 main_screen.gd 的 preload

确认无其他引用后，从 `main_screen.gd` 中移除对应的 `preload`。

### Step 4: 删除文件（最后一步）

确认以下全部满足后才能删除：
- 无其他文件引用
- main_screen.gd 已移除 preload
- 对应 UiPage 已完全验证
- 已通过 FeatureAudit

---

## main_screen.gd 引用状态

`main_screen.gd` 当前仍通过 `const Xxx = preload(...)` 引用全部 25 个控制器。

每个控制器的退场必须同步更新 `main_screen.gd` 中的对应引用。

---

## 注意事项

1. **不要直接删除** 任何控制器文件，除非已完成全部退场流程
2. **不要在控制器中调用新业务** 的 `preload`，避免增加依赖
3. **保持函数签名不变**，避免破坏 `main_screen.gd` 的调用
4. **如有 Parse Error**，优先修复语法，不要借机重构业务
