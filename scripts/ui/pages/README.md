# scripts/ui/pages/ 目录说明

> 本目录存放所有 UiPage 页面脚本和子控制器。
> 规则：所有新页面必须继承 UiPage，所有旧页面逐步迁移到 UiPage 规范。

---

## 目录结构

```text
scripts/ui/pages/
├── system_page.gd              # 系统入口页 (UiPage)
├── settings_page.gd            # 设置页 (UiPage)
├── game_environment_page.gd    # 游戏环境参数页 (UiPage)
├── save_load_page.gd           # 存读档页 (UiPage)
├── feature_stub_page.gd        # 功能未接入兜底页 (UiPage)
├── intel_page.gd               # 情报主页 (UiPage)
├── market_page.gd              # 市场页 (UiPage)
├── auction_page.gd             # 拍卖行页 (UiPage)
├── industry_page.gd            # 产业页 (UiPage)
├── caravan_page.gd             # 商队页 (UiPage)
├── family_page.gd              # 家族页 (UiPage)
├── kingdom_page.gd             # 王国页 (UiPage)
├── character_page.gd           # 角色详情页 (UiPage)
├── pet_page.gd                 # 宠物页 (UiPage)
├── team_page.gd                # 队伍页 (UiPage)
├── inventory_page.gd           # 背包页 (UiPage)
├── task_page.gd                # 任务页 (UiPage)
├── codex_page.gd               # 图鉴页 (UiPage)
├── chronicle_page.gd           # 编年史页 (UiPage)
├── feature_page.gd             # 功能页 (UiPage)
├── location_service_page.gd    # 地点服务页 (UiPage)
├── military_transfer_page.gd   # 军事调动页 (UiPage)
├── service_npc_panel.gd        # 专属 NPC 服务面板 (UiPage)
│
├── intel/                      # 情报子控制器 (静态)
│   ├── intel_concept_controller.gd
│   ├── intel_locations_controller.gd
│   ├── intel_goods_controller.gd
│   ├── intel_caravan_controller.gd
│   ├── intel_officials_controller.gd
│   ├── intel_codex_controller.gd
│   ├── intel_equipment_controller.gd
│   ├── intel_events_controller.gd
│   ├── intel_kingdom_family_controller.gd
│   └── intel_actions_controller.gd
│
├── kingdom/                    # 王国子控制器 (静态)
│   ├── kingdom_info_controller.gd
│   ├── kingdom_position_controller.gd
│   ├── kingdom_tax_controller.gd
│   ├── kingdom_diplomacy_controller.gd
│   ├── kingdom_family_controller.gd
│   ├── kingdom_locations_controller.gd
│   ├── kingdom_resources_controller.gd
│   ├── kingdom_warehouse_controller.gd
│   ├── kingdom_internal_affairs_controller.gd
│   └── kingdom_official_commerce_controller.gd
│
├── family/                     # 家族子控制器 (静态)
│   ├── family_info_controller.gd
│   ├── family_members_controller.gd
│   ├── family_rules_controller.gd
│   ├── family_warehouse_controller.gd
│   ├── family_industries_controller.gd
│   ├── family_diplomacy_controller.gd
│   └── family_private_caravan_controller.gd
│
├── character/                  # 角色子控制器 (静态)
│   ├── character_detail_controller.gd
│   ├── character_dialogue_controller.gd
│   ├── character_gift_controller.gd
│   └── character_duel_controller.gd
│
├── pet/                        # 宠物子控制器 (静态)
│   ├── pet_list_controller.gd
│   ├── pet_detail_controller.gd
│   └── pet_capture_controller.gd
│
├── location_tax_controller.gd       # 地点-税收 (静态)
├── location_garrison_controller.gd  # 地点-驻军 (静态)
├── location_warehouse_controller.gd # 地点-仓库 (静态)
└── location_info_controller.gd      # 地点-信息 (静态)
```

---

## 页面脚本规范

### 1. 必须继承 UiPage

```gdscript
extends UiPage
class_name XxxPage
```

### 2. 生命周期方法

```gdscript
func on_show(context: Dictionary = {}) -> void:
    _context = context.duplicate(true)
    visible = true
    refresh()

func on_hide() -> void:
    visible = false

func refresh() -> void:
    # 刷新页面数据
    pass
```

### 3. action 发射规范

```gdscript
# 正确：发射 action 给 game_shell 处理
action_requested.emit(&"economy.market", {})

# 错误：直接打开页面
UiRouter.open_page(&"market", {})
```

### 4. 关闭页面

```gdscript
close_requested.emit()
```

---

## 子控制器规范

### 1. 必须是静态的

```gdscript
extends RefCounted

static func render(page: Control, context: Dictionary = {}) -> void:
    pass
```

### 2. 必须通过 page 发射 action

```gdscript
# 正确
page.emit_signal("action_requested", &"character.detail", {"npc_id": npc_id})

# 错误
action_requested.emit(...)  # 子控制器没有 action_requested 信号
```

### 3. 禁止直接访问页面实例变量

```gdscript
# 正确
page.set_meta("popup", popup)
var popup = page.get_meta("popup")

# 错误
_scene_popup = popup  # 子控制器不应该有实例变量
```

---

## 迁移状态

| 页面 | 状态 | 说明 |
|------|------|------|
| system_page | 已统一 | 继承 UiPage，发射 action |
| settings_page | 已统一 | 继承 UiPage，发射 action |
| intel_page | 已统一 | 继承 UiPage，子控制器待规范化 |
| market_page | 已统一 | 继承 UiPage |
| feature_stub_page | 需修正 | 当前 extends Control，需改为 extends UiPage |
| game_environment_page | 待确认 | 需检查是否符合 UiPage |
| save_load_page | 待确认 | 需检查是否符合 UiPage |
| 其他页面 | 待确认 | 需逐个检查 |

---

## 新增页面规则

1. 创建 `.tscn` 场景文件到 `scenes/ui/pages/`
2. 创建 `.gd` 脚本文件到 `scripts/ui/pages/`
3. 脚本必须 `extends UiPage`
4. 注册到 `scripts/ui/navigation/ui_page_registry.gd`
5. 创建 `feature.json` 到 `data/foundation/features/<system>/<feature>/`
6. 创建 `DESIGN.md` 到同一目录
7. 在 `scripts/foundation/routes/<system>_routes.gd` 中登记路由
