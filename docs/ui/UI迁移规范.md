# UI 迁移规范

> 用途：约束 Codex / Trae 在 UI 迁移阶段的行为，防止乱改页面、重复造轮子、破坏架构。
> 生效范围：《UI 迁移与页面统一重做执行与验证计划》全部 Phase。

---

## 1. 页面基类规范

### 1.1 所有新页面必须继承 UiPage

```gdscript
extends UiPage
class_name XxxPage
```

### 1.2 必须实现的生命周期方法

| 方法 | 说明 |
|------|------|
| `on_show(context: Dictionary = {})` | 页面显示时调用，接收上下文参数 |
| `on_hide()` | 页面隐藏时调用 |
| `refresh()` | 刷新页面数据 |
| `reset_page_state()` | 重置页面内部状态（可选） |
| `get_context() -> Dictionary` | 返回当前上下文副本（可选） |

### 1.3 禁止在页面中直接操作路由

禁止：
```gdscript
UiRouter.open_page(...)
game_shell.open_page(...)
get_tree().change_scene_to_file(...)
```

允许：
```gdscript
# 发射 action 给 game_shell 处理
action_requested.emit(&"economy.location_tax", {"location_id": location_id})

# 关闭当前页面
close_requested.emit()
```

---

## 2. 页面注册规范

### 2.1 必须注册到 UiPageRegistry

在 `scripts/ui/navigation/ui_page_registry.gd` 的 `PAGES` 字典中添加：

```gdscript
&"page_id": "res://scenes/ui/pages/xxx_page.tscn"
```

### 2.2 必须在 feature.json 中登记

每个功能必须有：
```json
{
  "system_id": "system",
  "feature_id": "settings",
  "full_id": "system.settings",
  "page_id": "settings",
  "implemented": true
}
```

### 2.3 必须在路由中登记

在对应 `scripts/foundation/routes/<system>_routes.gd` 中添加路由条目。

---

## 3. 页面 action 规范

### 3.1 页面内部跳转必须 emit action

```gdscript
# 正确：通过 action_requested 发射，由 game_shell 转 Foundation 处理
action_requested.emit(&"character.detail", {"npc_id": npc_id})

# 错误：直接打开其他页面
UiRouter.open_page(&"character", {"npc_id": npc_id})
```

### 3.2 action 格式必须使用 full_id

```text
economy.market
military.transfer
character.detail
system.settings
```

禁止使用短格式：
```text
market
transfer
detail
settings
```

---

## 4. 旧 Controller 规范

### 4.1 禁止在旧 Controller 中新增业务

`scripts/ui/controllers/` 目录已冻结。只允许：
- 兼容转发（thin compatibility call）
- 删除标记为 deprecated 的代码
- 修复导致 Parse Error 的语法问题

### 4.2 禁止 main_screen.gd 新增业务

`main_screen.gd` 只保留状态变量和 Controller 转发调用，不允许新增业务逻辑。

---

## 5. 组件复用规范

### 5.1 列表/树状项优先使用 ExpandableEntry

适用场景：
- 情报：地点一览、商品一览、商队一览、概念百科
- 王国：税收、领地
- 家族：产业
- 地点：仓库、驻军、税收
- 村庄：资源点
- 官商/私商条目
- 士兵/驻军/护卫条目

### 5.2 UI 元素优先使用 UiThemeFactory

适用场景：
- 页面标题
- 按钮样式
- 卡片容器
- 分隔线
- 空状态提示

---

## 6. 静态 Controller 规范

### 6.1 子控制器必须是静态的

```gdscript
extends RefCounted

static func render(page: Control, context: Dictionary = {}) -> void:
    pass
```

### 6.2 静态 controller 规则

- 第一个参数必须是 `page: Control`
- 不得直接访问 `action_requested`，必须使用 `page.emit_signal("action_requested", action, payload)`
- 不得直接访问页面实例变量，除非通过 `page.xxx` 或 `page.get_meta/set_meta`
- 避免使用 `:=`，使用显式类型或 `var x = ...`

---

## 7. 游戏参数规范

### 7.1 新增可调参数必须登记

任何新增可调游戏参数，必须同步完成：
1. 登记到 `data/foundation/game_params/default_game_params.json`
2. 登记到 `data/foundation/game_params/game_param_schema.json`
3. 在"系统 -> 游戏环境参数"中可见
4. 如果 `editable=true`，页面中必须能修改和重置
5. 业务代码通过 `GameParamService` 读取

### 7.2 禁止硬编码可调参数

禁止：
```gdscript
var tax_rate = 0.1
var caravan_speed = 1.0
```

允许：
```gdscript
var tax_rate = GameParamService.get_float("economy.tax.default_location_tax_rate")
```

---

## 8. 迁移执行规范

### 8.1 一次只迁移一个页面

不允许一次性修改多个页面的核心逻辑。

### 8.2 每次迁移后必须验证

1. 入口能否正常打开
2. FeatureStub 是否正常兜底
3. Godot 有无 Parse Error
4. FeatureAudit 是否 0 error / 0 warning
5. 旧功能入口是否仍然可用

### 8.3 旧代码保留原则

- 旧 Controller 不要直接删除，改为 deprecated wrapper
- 旧页面入口保留兼容，直到新页面完全验证通过
- 删除前必须确认无其他文件引用

---

## 9. 禁止事项

```text
不要重写业务逻辑。
不要改存档结构。
不要重写 World / Economy / Military / Character 等系统服务。
不要新增玩法。
不要直接删除旧 controller。
不要直接删除 main_screen.gd。
不要绕过 Foundation 打开业务页面。
不要把页面逻辑塞回 game_shell.gd。
不要把业务计算塞进 Foundation。
```

---

## 10. 验收标准

一个页面迁移完成的标准：

- [ ] 继承 UiPage
- [ ] 注册到 UiPageRegistry
- [ ] 有对应的 feature.json
- [ ] 有对应的 DESIGN.md
- [ ] 在 Foundation route 中登记
- [ ] 页面 action 使用 action_requested 发射
- [ ] 不直接调用 UiRouter.open_page
- [ ] 入口验证通过
- [ ] FeatureStub 验证通过
- [ ] Godot 无 Parse Error
- [ ] FeatureAudit 0 error / 0 warning
