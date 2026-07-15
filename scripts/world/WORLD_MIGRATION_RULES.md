# World 业务文件迁移规则

> 本文件为 `scripts/world/` 中非 World 职责业务文件的迁移规范。
> 所有迁移必须遵守以下规则。

---

## 1. World.gd 职责边界

`world.gd`（autoload）只保留以下职责：

```text
- 世界状态（WorldState）管理
- 时间推进（day/month/year）
- 大地图移动
- 发现视野
- 地点查询
- NPC 位置
- 月度结算入口
- 世界初始化
- 兼容门面（过渡期间转发到新系统）
```

---

## 2. Deprecated Compatibility Wrapper 规则

迁移业务文件后，原 `scripts/world/` 中的旧文件**不得直接删除**。

旧文件必须改为 **deprecated compatibility wrapper**，格式如下：

```gdscript
# Deprecated compatibility wrapper.
# New code must use res://scripts/<target_system>/<target_file>.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/<target_system>/<target_file>.gd")

# Forward all public API calls
static func some_method(arg1, arg2):
    return _REAL.some_method(arg1, arg2)
```

### Wrapper 必须满足：

1. 文件头必须包含注释：
   ```gdscript
   # Deprecated compatibility wrapper.
   # New code must use res://scripts/<target_system>/...
   ```
2. 必须保持旧 public API 完全不变。
3. Wrapper 只做转发，不新增业务逻辑。
4. 如果原文件是 autoload 或 class_name，wrapper 不能声明相同的 class_name。

---

## 3. 迁移顺序

每次只迁移一个 world 子系统。建议顺序：

```text
1. appearance_system.gd → scripts/character/        [Phase 4]
2. npc_service.gd → scripts/character/              [Phase 4]
3. pet_system.gd → scripts/companions/              [Phase 5]
4. soldier_system.gd → scripts/military/soldiers/   [Phase 6]
5. inventory_service.gd → scripts/economy/inventory/ [Phase 7A]
6. trade_service.gd → scripts/economy/trade/         [Phase 7B]
7. auction_system.gd → scripts/economy/auction/      [Phase 8]
8. industry_service.gd → scripts/economy/industry/   [Phase 9]
9. industry_system.gd → scripts/economy/industry/    [Phase 9]
10. kingdom_service.gd → scripts/kingdom/             [Phase 10A]
11. diplomacy_system.gd → scripts/kingdom/          [Phase 10B]
12. ai_config_system.gd → scripts/foundation/core_features/api_settings/ [Phase 11]
```

---

## 4. 迁移后自检

每个文件迁移完成后，必须检查：

```text
1. Godot 无 Parse Error。
2. 旧调用方（通过 World autoload 或直接 preload）不报错。
3. wrapper 文件存在且转发正确。
4. 对应功能入口（Foundation route）能正常打开。
5. 相关页面不报错。
6. world.gd 能正常加载。
```

如果出现 Parse Error、world.gd 加载失败、入口打不开，**立即停止并报告**。

---

## 5. world.gd 更新规则

迁移一个子系统后，如果 world.gd 中有对该子系统的 preload 或引用：

1. 将 preload 指向新路径。
2. 旧 preload 保留但注释为 deprecated。
3. 如果旧文件已改为 wrapper，world.gd 可以继续引用 wrapper 或直接引用新文件。
4. 不改动 world.gd 的 public 方法签名。

---

## 6. 禁止

```text
- 不要直接删除 world/ 中的旧文件。
- 不要一次迁移多个子系统。
- 不要在迁移过程中新增玩法。
- 不要修改存档结构。
- 不要改动 UI 页面。
```
