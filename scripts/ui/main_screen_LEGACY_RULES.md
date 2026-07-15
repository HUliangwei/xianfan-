# main_screen.gd -- Legacy 规则

> **main_screen.gd 是历史遗留的主界面入口，已冻结核心结构。**
> 新业务逻辑不得直接写在 main_screen.gd 中。

---

## 冻结规则

### 不允许

- 不允许在 `main_screen.gd` 中新增业务功能方法。
- 不允许在 `main_screen.gd` 中直接引用 `scripts/ui/controllers/` 中的新增控制器。
- 不允许在 `main_screen.gd` 中新增页面路由逻辑（硬编码 open_page）。

### 只允许

- 只允许对已有方法做**兼容转发**（将调用转发到新的 system 服务）。
- 只允许 Bug 修复。
- 只允许更新已有的 preload 路径以指向新的 system 目录。

---

## 新页面必须进入 UiPage + Foundation route

1. 在 `scripts/ui/pages/` 下创建新的 UiPage 子类（`extends UiPage`）。
2. 在 `data/foundation/features/<system>/<feature>/feature.json` 中登记路由，配置：
   - `full_id`
   - `page_id`
   - `implemented: true`
   - `entry_sources` 或 `entry_points`
3. 在 `scripts/ui/navigation/ui_page_registry.gd` 中注册 page_id。
4. 确保通过 FeatureAuditService 的全部 12 项审计检查。

---

## 新业务必须进入对应 system 目录

| 业务领域 | 目标目录 |
|---------|---------|
| 经济 | `scripts/economy/` |
| 角色 | `scripts/character/` |
| 伙伴/宠物 | `scripts/companions/` |
| 王国 | `scripts/kingdom/` |
| 军事 | `scripts/military/` |
| 家族 | `scripts/family/` |
| 存档 | `scripts/save/` |
| 系统基础 | `scripts/foundation/` |

---

## 新可调参数必须进入 Game Parameters

1. 在 `data/foundation/game_params/game_param_schema.json` 中定义。
2. 在 `data/foundation/game_params/default_game_params.json` 中添加默认值。
3. editable=true 参数必须设置 `visible_in_environment_page: true`。

---

## 兼容转发示例

```gdscript
# main_screen.gd 中的兼容转发示例
# 将旧调用转发到新 system 服务
func _open_shell_page(page_id, context):
    # 通过 UiPage 打开
    UiPageManager.open_page(page_id, context)
```

---

## 与 controllers/ 的关系

`main_screen.gd` 不应再直接 preload `scripts/ui/controllers/` 中的文件。
如需引用已有控制器的功能，应通过对应的 system 服务调用。
如果发现 `main_screen.gd` 中仍包含 `scripts/ui/controllers` 的引用，
FeatureAuditService 将报告 `legacy_controllers_referenced` 警告。
